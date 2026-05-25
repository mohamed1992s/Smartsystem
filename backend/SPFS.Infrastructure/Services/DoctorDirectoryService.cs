using Microsoft.EntityFrameworkCore;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class DoctorDirectoryService : IDoctorDirectoryService
{
    private static readonly SpecialtyMetadata[] KnownSpecialties =
    {
        new(
            "Cardiology",
            "قلب",
            "Heart and blood vessels",
            "القلب والأوعية الدموية",
            "heart"),
        new(
            "Dermatology",
            "جلدية",
            "Skin and hair conditions",
            "أمراض الجلد والشعر",
            "skin"),
        new(
            "Pediatrics",
            "أطفال",
            "Children and newborn care",
            "رعاية الأطفال وحديثي الولادة",
            "child"),
        new(
            "Orthopedics",
            "عظام",
            "Bones, joints, and fractures",
            "العظام والمفاصل والكسور",
            "bone"),
        new(
            "Neurology",
            "مخ وأعصاب",
            "Brain and nervous system",
            "المخ والأعصاب",
            "brain"),
        new(
            "Internal Medicine",
            "باطنة",
            "General adult diseases",
            "الأمراض الباطنية العامة",
            "medicine"),
        new(
            "Dentistry",
            "أسنان",
            "Teeth and oral health",
            "الأسنان وصحة الفم",
            "tooth"),
        new(
            "ENT",
            "أنف وأذن",
            "Ear, nose, and throat",
            "الأنف والأذن والحنجرة",
            "ent"),
        new(
            "Ophthalmology",
            "عيون",
            "Eye diseases and vision",
            "أمراض العيون والرؤية",
            "eye"),
        new(
            "General Surgery",
            "جراحة عامة",
            "Surgical consultation",
            "الاستشارات الجراحية",
            "surgery")
    };

    private static readonly IReadOnlyDictionary<string, SpecialtyMetadata> MetadataByName =
        KnownSpecialties.ToDictionary(s => Normalize(s.Name), StringComparer.OrdinalIgnoreCase);

    private static readonly IReadOnlyDictionary<string, string> SpecialtyAliases =
        new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            [Normalize("Internal")] = "Internal Medicine",
            [Normalize("Eyes")] = "Ophthalmology",
            [Normalize("Eye")] = "Ophthalmology"
        };

    private readonly AppDbContext _db;

    public DoctorDirectoryService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<DoctorSpecialtiesResponseDto> GetSpecialtiesAsync(
        CancellationToken cancellationToken = default)
    {
        var doctors = await QueryActiveDoctorProfiles()
            .Select(d => d.Specialization)
            .ToListAsync(cancellationToken);

        var counts = new Dictionary<string, SpecialtyCount>(StringComparer.OrdinalIgnoreCase);
        foreach (var value in doctors)
        {
            var name = CanonicalizeSpecialty(value);
            if (string.IsNullOrWhiteSpace(name))
                continue;

            if (counts.TryGetValue(name, out var existing))
            {
                existing.Count++;
            }
            else
            {
                counts[name] = new SpecialtyCount(name, 1);
            }
        }

        return new DoctorSpecialtiesResponseDto
        {
            Specialties = counts.Values
                .Select(s => MapSpecialty(s.Name, s.Count))
                .OrderBy(s => GetSpecialtyOrder(s.Name))
                .ThenBy(s => s.Name)
                .ToList()
        };
    }

    public async Task<DoctorsResponseDto> GetDoctorsAsync(
        string? specialty = null,
        CancellationToken cancellationToken = default)
    {
        var doctors = await QueryActiveDoctorProfiles()
            .OrderBy(d => d.User.FullName)
            .Select(d => new DoctorDirectoryProjection(
                d.DoctorId,
                d.UserId,
                d.User.FullName,
                d.User.Email,
                d.User.PhoneNumber,
                d.User.AvatarUrl,
                d.Specialization,
                d.PhoneNumber))
            .ToListAsync(cancellationToken);

        var selectedSpecialty = CanonicalizeSpecialty(specialty);
        if (!string.IsNullOrWhiteSpace(selectedSpecialty))
        {
            doctors = doctors
                .Where(d => string.Equals(
                    CanonicalizeSpecialty(d.Specialization),
                    selectedSpecialty,
                    StringComparison.OrdinalIgnoreCase))
                .ToList();
        }

        return new DoctorsResponseDto
        {
            Doctors = doctors.Select(MapDoctor).ToList()
        };
    }

    private IQueryable<Doctor> QueryActiveDoctorProfiles()
    {
        var doctorRoleIdQuery = _db.Roles
            .Where(r => r.Name == RoleNames.Doctor)
            .Select(r => r.Id);

        return _db.Doctors
            .AsNoTracking()
            .Include(d => d.User)
            .Where(d => d.User.IsActive)
            .Where(d => _db.UserRoles.Any(ur =>
                ur.UserId == d.UserId && doctorRoleIdQuery.Contains(ur.RoleId)));
    }

    private static DoctorSpecialtyDto MapSpecialty(string name, int count)
    {
        var metadata = GetMetadata(name);
        return new DoctorSpecialtyDto
        {
            Name = metadata?.Name ?? name,
            NameAr = metadata?.NameAr,
            Description = metadata?.Description,
            DescriptionAr = metadata?.DescriptionAr,
            DoctorCount = count,
            Icon = metadata?.Icon
        };
    }

    private static DoctorDirectoryItemDto MapDoctor(DoctorDirectoryProjection doctor)
    {
        var specialty = CanonicalizeSpecialty(doctor.Specialization);
        var phone = string.IsNullOrWhiteSpace(doctor.DoctorPhoneNumber)
            ? doctor.UserPhoneNumber ?? string.Empty
            : doctor.DoctorPhoneNumber;

        return new DoctorDirectoryItemDto
        {
            Id = doctor.UserId,
            DoctorId = doctor.DoctorId,
            UserId = doctor.UserId,
            Name = doctor.FullName,
            FullName = doctor.FullName,
            Email = doctor.Email ?? string.Empty,
            Phone = phone,
            PhoneNumber = phone,
            Role = RoleNames.Doctor,
            Specialty = specialty,
            Specialization = specialty,
            AvatarUrl = doctor.AvatarUrl
        };
    }

    private static SpecialtyMetadata? GetMetadata(string specialty)
    {
        var normalized = Normalize(specialty);
        return MetadataByName.TryGetValue(normalized, out var metadata)
            ? metadata
            : null;
    }

    private static int GetSpecialtyOrder(string specialty)
    {
        var normalized = Normalize(specialty);
        for (var i = 0; i < KnownSpecialties.Length; i++)
        {
            if (Normalize(KnownSpecialties[i].Name) == normalized)
                return i;
        }

        return int.MaxValue;
    }

    private static string CanonicalizeSpecialty(string? specialty)
    {
        var trimmed = specialty?.Trim() ?? string.Empty;
        if (trimmed.Length == 0)
            return string.Empty;

        var normalized = Normalize(trimmed);
        if (SpecialtyAliases.TryGetValue(normalized, out var alias))
            return alias;

        return MetadataByName.TryGetValue(normalized, out var metadata)
            ? metadata.Name
            : trimmed;
    }

    private static string Normalize(string value) =>
        value.Trim().ToLowerInvariant().Replace(" ", string.Empty);

    private sealed record SpecialtyMetadata(
        string Name,
        string NameAr,
        string Description,
        string DescriptionAr,
        string Icon);

    private sealed class SpecialtyCount
    {
        public SpecialtyCount(string name, int count)
        {
            Name = name;
            Count = count;
        }

        public string Name { get; }
        public int Count { get; set; }
    }

    private sealed record DoctorDirectoryProjection(
        int DoctorId,
        string UserId,
        string FullName,
        string? Email,
        string? UserPhoneNumber,
        string? AvatarUrl,
        string Specialization,
        string DoctorPhoneNumber);
}
