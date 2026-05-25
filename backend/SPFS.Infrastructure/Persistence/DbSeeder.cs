using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;

namespace SPFS.Infrastructure.Persistence;

/// <summary>
/// Applies pending migrations and seeds the four roles + a default
/// ServiceManagement (admin) account so the system is usable on first run.
/// </summary>
public static class DbSeeder
{
    public const string DefaultAdminEmail = "admin@spfs.local";
    public const string DefaultAdminPassword = "Admin@123";

    private const string DoctorSeedPassword = "Doctor@12345";
    private const string PatientSeedPassword = "Patient@12345";
    private const int MinimumDevelopmentDoctorsPerSpecialty = 5;

    private static readonly string[] DevelopmentDoctorNames =
    {
        "Ahmed",
        "Mona",
        "Omar",
        "Sara",
        "Youssef"
    };

    private static readonly DoctorSeed[] DefaultDoctors =
    {
        new("Dr. Ahmed Hassan", "doctor1@napd.com", DoctorSeedPassword, "Cardiology", "01000000001"),
        new("Dr. Mona Ali", "doctor2@napd.com", DoctorSeedPassword, "Dermatology", "01000000002"),
        new("Dr. Omar Khaled", "doctor3@napd.com", DoctorSeedPassword, "Pediatrics", "01000000003")
    };

    private static readonly PatientSeed[] DefaultPatients =
    {
        new(
            "Patient Ahmed",
            "patient1@napd.com",
            PatientSeedPassword,
            new DateTime(1990, 1, 1),
            Gender.Male,
            "01000000011",
            "General follow-up",
            "doctor1@napd.com"),
        new(
            "Patient Sara",
            "patient2@napd.com",
            PatientSeedPassword,
            new DateTime(1992, 6, 15),
            Gender.Female,
            "01000000012",
            "General follow-up",
            "doctor2@napd.com"),
        new(
            "Patient Mohamed",
            "patient3@napd.com",
            PatientSeedPassword,
            new DateTime(1988, 9, 20),
            Gender.Male,
            "01000000013",
            "General follow-up",
            "doctor3@napd.com")
    };

    private static readonly SpecialtySeed[] DevelopmentSpecialties =
    {
        new("Cardiology", "cardiology"),
        new("Dermatology", "dermatology"),
        new("Pediatrics", "pediatrics"),
        new("Orthopedics", "orthopedics"),
        new("Neurology", "neurology"),
        new("Internal Medicine", "internal-medicine"),
        new("Dentistry", "dentistry"),
        new("ENT", "ent"),
        new("Ophthalmology", "ophthalmology"),
        new("General Surgery", "general-surgery")
    };

    public static async Task SeedAsync(IServiceProvider services, bool seedDevelopmentData = false)
    {
        using var scope = services.CreateScope();
        var sp = scope.ServiceProvider;

        var db = sp.GetRequiredService<AppDbContext>();
        await db.Database.MigrateAsync();

        var roleManager = sp.GetRequiredService<RoleManager<IdentityRole>>();
        foreach (var role in RoleNames.All)
        {
            if (!await roleManager.RoleExistsAsync(role))
                await roleManager.CreateAsync(new IdentityRole(role));
        }

        var userManager = sp.GetRequiredService<UserManager<ApplicationUser>>();
        var admin = await userManager.FindByEmailAsync(DefaultAdminEmail);
        if (admin == null)
        {
            admin = new ApplicationUser
            {
                UserName = DefaultAdminEmail,
                Email = DefaultAdminEmail,
                FullName = "Service Management",
                EmailConfirmed = true,
                IsActive = true
            };

            var result = await userManager.CreateAsync(admin, DefaultAdminPassword);
            if (!result.Succeeded)
                throw new InvalidOperationException(
                    "Failed to seed admin: " + string.Join("; ", result.Errors.Select(e => e.Description)));

            await userManager.AddToRoleAsync(admin, RoleNames.ServiceManagement);
        }

        var doctorsByEmail = new Dictionary<string, Doctor>(StringComparer.OrdinalIgnoreCase);
        foreach (var seed in DefaultDoctors)
        {
            var doctor = await EnsureDoctorAsync(userManager, db, seed);
            if (doctor != null)
                doctorsByEmail[seed.Email] = doctor;
        }

        foreach (var seed in DefaultPatients)
        {
            if (doctorsByEmail.TryGetValue(seed.AssignedDoctorEmail, out var doctor))
                await EnsurePatientAsync(userManager, db, seed, doctor.DoctorId);
        }

        if (seedDevelopmentData)
        {
            await SeedDevelopmentTestDataAsync(userManager, db);
        }
    }

    private static async Task<Doctor?> EnsureDoctorAsync(
        UserManager<ApplicationUser> userManager,
        AppDbContext db,
        DoctorSeed seed)
    {
        var existingUser = await userManager.FindByEmailAsync(seed.Email);
        if (existingUser != null)
        {
            return await db.Doctors
                .AsNoTracking()
                .FirstOrDefaultAsync(d => d.UserId == existingUser.Id);
        }

        await using var transaction = await db.Database.BeginTransactionAsync();

        var createdUser = await CreateIdentityUserAsync(
            userManager,
            seed.FullName,
            seed.Email,
            seed.Password,
            RoleNames.Doctor);

        var doctor = new Doctor
        {
            UserId = createdUser.Id,
            Specialization = seed.Specialization,
            PhoneNumber = seed.PhoneNumber
        };

        db.Doctors.Add(doctor);
        await db.SaveChangesAsync();
        await transaction.CommitAsync();
        return doctor;
    }

    private static async Task EnsurePatientAsync(
        UserManager<ApplicationUser> userManager,
        AppDbContext db,
        PatientSeed seed,
        int doctorId)
    {
        if (await userManager.FindByEmailAsync(seed.Email) != null)
            return;

        await using var transaction = await db.Database.BeginTransactionAsync();

        var createdUser = await CreateIdentityUserAsync(
            userManager,
            seed.FullName,
            seed.Email,
            seed.Password,
            RoleNames.Patient);

        var patient = new Patient
        {
            UserId = createdUser.Id,
            DoctorId = doctorId,
            DateOfBirth = seed.DateOfBirth,
            Gender = seed.Gender,
            PhoneNumber = seed.PhoneNumber,
            Diagnosis = seed.Diagnosis,
            DischargeDate = DateTime.UtcNow.Date
        };

        db.Patients.Add(patient);
        await db.SaveChangesAsync();
        await transaction.CommitAsync();
    }

    private static async Task SeedDevelopmentTestDataAsync(
        UserManager<ApplicationUser> userManager,
        AppDbContext db)
    {
        await DevelopmentHospitalDataSeeder.SeedAsync(db);

        await EnsureDevelopmentSpecialtyDoctorsAsync(userManager, db);
    }

    private static async Task EnsureDevelopmentSpecialtyDoctorsAsync(
        UserManager<ApplicationUser> userManager,
        AppDbContext db)
    {
        for (var specialtyIndex = 0; specialtyIndex < DevelopmentSpecialties.Length; specialtyIndex++)
        {
            var specialty = DevelopmentSpecialties[specialtyIndex];
            var doctorsInSpecialty = await CountActiveDoctorsBySpecialtyAsync(db, specialty.Name);
            var doctorIndex = 1;

            while (doctorsInSpecialty < MinimumDevelopmentDoctorsPerSpecialty)
            {
                var result = await EnsureDevelopmentDoctorAsync(
                    userManager,
                    db,
                    specialty,
                    doctorIndex,
                    GenerateDoctorPhone(specialtyIndex + 1, doctorIndex));

                if (result.Created)
                    doctorsInSpecialty++;

                doctorIndex++;

                if (doctorIndex > 100)
                    throw new InvalidOperationException(
                        $"Could not seed enough doctors for specialty '{specialty.Name}'.");
            }
        }
    }

    private static async Task<int> CountActiveDoctorsBySpecialtyAsync(
        AppDbContext db,
        string specialty)
    {
        var normalized = specialty.Trim().ToLowerInvariant();
        return await db.Doctors
            .AsNoTracking()
            .Include(d => d.User)
            .CountAsync(d =>
                d.User.IsActive &&
                d.Specialization.Trim().ToLower() == normalized);
    }

    private static async Task<DevelopmentDoctorResult> EnsureDevelopmentDoctorAsync(
        UserManager<ApplicationUser> userManager,
        AppDbContext db,
        SpecialtySeed specialty,
        int doctorIndex,
        string phoneNumber)
    {
        var email = $"doctor.{specialty.Slug}.{doctorIndex}@napd.com";
        var existingUser = await userManager.FindByEmailAsync(email);
        if (existingUser != null)
        {
            return new DevelopmentDoctorResult(Created: false);
        }

        await using var transaction = await db.Database.BeginTransactionAsync();

        var createdUser = await CreateIdentityUserAsync(
            userManager,
            BuildDevelopmentDoctorName(specialty.Name, doctorIndex),
            email,
            DoctorSeedPassword,
            RoleNames.Doctor);

        var doctor = new Doctor
        {
            UserId = createdUser.Id,
            Specialization = specialty.Name,
            PhoneNumber = phoneNumber
        };

        db.Doctors.Add(doctor);
        await db.SaveChangesAsync();
        await transaction.CommitAsync();
        return new DevelopmentDoctorResult(Created: true);
    }

    private static string BuildDevelopmentDoctorName(string specialty, int doctorIndex)
    {
        var name = DevelopmentDoctorNames[(doctorIndex - 1) % DevelopmentDoctorNames.Length];
        return $"Dr. {name} {specialty}";
    }

    private static string GenerateDoctorPhone(int specialtyIndex, int doctorIndex) =>
        $"010{specialtyIndex:D2}{doctorIndex:D2}{specialtyIndex:D2}{doctorIndex:D2}";

    private static async Task<ApplicationUser> CreateIdentityUserAsync(
        UserManager<ApplicationUser> userManager,
        string fullName,
        string email,
        string password,
        string role)
    {
        var user = new ApplicationUser
        {
            UserName = email,
            Email = email,
            FullName = fullName,
            EmailConfirmed = true,
            IsActive = true
        };

        var createResult = await userManager.CreateAsync(user, password);
        if (!createResult.Succeeded)
            throw new InvalidOperationException(
                $"Failed to seed user '{email}': "
                + string.Join("; ", createResult.Errors.Select(e => e.Description)));

        var roleResult = await userManager.AddToRoleAsync(user, role);
        if (roleResult.Succeeded)
            return user;

        await userManager.DeleteAsync(user);
        throw new InvalidOperationException(
            $"Failed to assign role '{role}' to seeded user '{email}': "
            + string.Join("; ", roleResult.Errors.Select(e => e.Description)));
    }

    private sealed record DoctorSeed(
        string FullName,
        string Email,
        string Password,
        string Specialization,
        string PhoneNumber);

    private sealed record PatientSeed(
        string FullName,
        string Email,
        string Password,
        DateTime DateOfBirth,
        Gender Gender,
        string PhoneNumber,
        string Diagnosis,
        string AssignedDoctorEmail);

    private sealed record SpecialtySeed(string Name, string Slug);

    private sealed record DevelopmentDoctorResult(bool Created);
}
