using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.BloodBank;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class BloodBankService : IBloodBankService
{
    private static readonly string[] StandardBloodTypes =
    {
        "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"
    };

    private readonly AppDbContext _db;

    public BloodBankService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<IReadOnlyList<BloodInventoryDto>> GetInventoryAsync(CancellationToken ct = default)
    {
        await EnsureInventoryRowsAsync(ct);
        var items = await _db.BloodInventories
            .AsNoTracking()
            .OrderBy(i => i.BloodType)
            .ToListAsync(ct);

        return items.Select(MapInventory).ToList();
    }

    public async Task<BloodInventoryDto> GetInventoryByTypeAsync(string bloodType, CancellationToken ct = default)
    {
        var normalized = NormalizeBloodType(bloodType);
        var inventory = await GetOrCreateInventoryAsync(normalized, ct);
        return MapInventory(inventory);
    }

    public async Task<IReadOnlyList<BloodInventoryDto>> GetLowStockAsync(CancellationToken ct = default)
    {
        await EnsureInventoryRowsAsync(ct);
        var items = await _db.BloodInventories
            .AsNoTracking()
            .Where(i => i.AvailableUnits <= i.MinimumRequiredUnits)
            .OrderBy(i => i.AvailableUnits)
            .ThenBy(i => i.BloodType)
            .ToListAsync(ct);

        return items.Select(MapInventory).ToList();
    }

    public async Task<BloodInventoryDto> AdjustInventoryAsync(
        AdjustBloodInventoryRequest request,
        string? userId,
        CancellationToken ct = default)
    {
        var bloodType = NormalizeBloodType(request.BloodType);
        if (request.UnitsChange == 0)
            throw new AppException("UnitsChange cannot be zero.");

        var inventory = await GetOrCreateInventoryAsync(bloodType, ct);
        ApplyAvailableUnitsChange(
            inventory,
            request.UnitsChange,
            BloodInventoryChangeType.ManualAdjustment,
            CleanOptional(request.Reason, 1000) ?? "Manual inventory adjustment.",
            userId);

        await _db.SaveChangesAsync(ct);
        return MapInventory(inventory);
    }

    public async Task<IReadOnlyList<BloodDonationDto>> GetDonationsAsync(CancellationToken ct = default)
    {
        var donations = await _db.BloodDonations
            .AsNoTracking()
            .OrderByDescending(d => d.DonationDate)
            .ThenByDescending(d => d.CreatedAt)
            .Take(300)
            .ToListAsync(ct);

        return donations.Select(MapDonation).ToList();
    }

    public async Task<BloodDonationDto> GetDonationAsync(int id, CancellationToken ct = default)
    {
        var donation = await _db.BloodDonations
            .AsNoTracking()
            .FirstOrDefaultAsync(d => d.Id == id, ct)
            ?? throw new NotFoundException("Blood donation not found.");

        return MapDonation(donation);
    }

    public async Task<BloodDonationDto> CreateDonationAsync(
        CreateBloodDonationRequest request,
        string? userId,
        CancellationToken ct = default)
    {
        var bloodType = NormalizeBloodType(request.DonorBloodType);
        if (request.UnitsDonated <= 0)
            throw new AppException("Units donated must be greater than zero.");

        var inventory = await GetOrCreateInventoryAsync(bloodType, ct);
        var now = DateTime.UtcNow;
        var donation = new BloodDonation
        {
            DonorName = CleanRequired(request.DonorName, "Donor name", 200),
            DonorPhone = CleanOptional(request.DonorPhone, 30),
            DonorBloodType = bloodType,
            UnitsDonated = request.UnitsDonated,
            DonationDate = request.DonationDate,
            Notes = CleanOptional(request.Notes, 1000),
            CreatedByUserId = userId,
            CreatedAt = now
        };

        _db.BloodDonations.Add(donation);
        ApplyAvailableUnitsChange(
            inventory,
            request.UnitsDonated,
            BloodInventoryChangeType.DonationAdded,
            "Blood donation added.",
            userId);

        await _db.SaveChangesAsync(ct);
        return MapDonation(donation);
    }

    public async Task<BloodRequestDto> CreateRequestAsync(
        CreateBloodRequestRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var bloodType = NormalizeBloodType(request.RequestedBloodType);
        if (request.UnitsRequested <= 0)
            throw new AppException("Units requested must be greater than zero.");

        var patient = await ResolveRequestPatientAsync(request.PatientId, callerUserId, isAdmin, isDoctor, isPatient, ct);
        var doctorId = await ResolveRequestDoctorIdAsync(callerUserId, isDoctor, patient, ct);

        var entity = new BloodRequest
        {
            PatientId = patient.PatientId,
            DoctorId = doctorId,
            RequestedBloodType = bloodType,
            UnitsRequested = request.UnitsRequested,
            Reason = CleanRequired(request.Reason, "Reason", 1000),
            Urgency = request.Urgency,
            Status = BloodRequestStatus.Pending,
            CreatedAt = DateTime.UtcNow
        };

        _db.BloodRequests.Add(entity);
        await _db.SaveChangesAsync(ct);

        return await LoadRequestDtoAsync(entity.Id, ct);
    }

    public async Task<IReadOnlyList<BloodRequestDto>> GetMyRequestsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var query = RequestQuery();

        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            query = query.Where(r => r.PatientId == patient.PatientId);
        }
        else if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            query = query.Where(r => r.DoctorId == doctor.DoctorId || r.Patient.DoctorId == doctor.DoctorId);
        }
        else
        {
            return Array.Empty<BloodRequestDto>();
        }

        var requests = await query
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);

        return requests.Select(MapRequest).ToList();
    }

    public async Task<IReadOnlyList<BloodRequestDto>> GetAllRequestsAsync(CancellationToken ct = default)
    {
        var requests = await RequestQuery()
            .OrderByDescending(r => r.CreatedAt)
            .Take(500)
            .ToListAsync(ct);

        return requests.Select(MapRequest).ToList();
    }

    public async Task<BloodRequestDto> GetRequestAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var request = await RequestQuery()
            .FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("Blood request not found.");

        await EnsureCanViewRequestAsync(request, callerUserId, isAdmin, isDoctor, isPatient, ct);
        return MapRequest(request);
    }

    public async Task<BloodRequestDto> UpdateRequestStatusAsync(
        int id,
        UpdateBloodRequestStatusRequest request,
        string callerUserId,
        CancellationToken ct = default)
    {
        var entity = await _db.BloodRequests
            .Include(r => r.Patient).ThenInclude(p => p.User)
            .Include(r => r.Doctor).ThenInclude(d => d.User)
            .FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("Blood request not found.");

        if (entity.Status == BloodRequestStatus.Fulfilled && request.Status != BloodRequestStatus.Fulfilled)
            throw new AppException("Fulfilled requests cannot be changed.");

        if (request.Status == BloodRequestStatus.Rejected &&
            string.IsNullOrWhiteSpace(request.RejectionReason))
        {
            throw new AppException("Rejection reason is required.");
        }

        var now = DateTime.UtcNow;

        if (request.Status == BloodRequestStatus.Fulfilled && entity.Status != BloodRequestStatus.Fulfilled)
        {
            var inventory = await GetOrCreateInventoryAsync(entity.RequestedBloodType, ct);
            ApplyAvailableUnitsChange(
                inventory,
                -entity.UnitsRequested,
                BloodInventoryChangeType.RequestFulfilled,
                $"Blood request #{entity.Id} fulfilled.",
                callerUserId);
            entity.FulfilledAt = now;
        }
        else if (request.Status == BloodRequestStatus.Approved && entity.Status != BloodRequestStatus.Approved)
        {
            var inventory = await GetOrCreateInventoryAsync(entity.RequestedBloodType, ct);
            AddInventoryLog(
                inventory,
                0,
                BloodInventoryChangeType.RequestApproved,
                $"Blood request #{entity.Id} approved.",
                callerUserId);
        }

        entity.Status = request.Status;
        entity.RejectionReason = request.Status == BloodRequestStatus.Rejected
            ? request.RejectionReason?.Trim()
            : null;
        entity.ReviewedByUserId = callerUserId;
        entity.UpdatedAt = now;

        await _db.SaveChangesAsync(ct);
        return await LoadRequestDtoAsync(entity.Id, ct);
    }

    public async Task<BloodRequestDto> CancelRequestAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var entity = await _db.BloodRequests
            .Include(r => r.Patient)
            .Include(r => r.Doctor)
            .FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("Blood request not found.");

        await EnsureCanViewRequestAsync(entity, callerUserId, isAdmin, isDoctor, isPatient, ct);

        if (entity.Status == BloodRequestStatus.Fulfilled)
            throw new AppException("Fulfilled requests cannot be cancelled.");

        if (entity.Status != BloodRequestStatus.Cancelled)
        {
            var inventory = await GetOrCreateInventoryAsync(entity.RequestedBloodType, ct);
            AddInventoryLog(
                inventory,
                0,
                BloodInventoryChangeType.RequestCancelled,
                $"Blood request #{entity.Id} cancelled.",
                callerUserId);

            entity.Status = BloodRequestStatus.Cancelled;
            entity.UpdatedAt = DateTime.UtcNow;
            entity.ReviewedByUserId = callerUserId;
            await _db.SaveChangesAsync(ct);
        }

        return await LoadRequestDtoAsync(entity.Id, ct);
    }

    private IQueryable<BloodRequest> RequestQuery() =>
        _db.BloodRequests
            .AsNoTracking()
            .Include(r => r.Patient).ThenInclude(p => p.User)
            .Include(r => r.Doctor).ThenInclude(d => d.User);

    private async Task<BloodRequestDto> LoadRequestDtoAsync(int id, CancellationToken ct)
    {
        var request = await RequestQuery()
            .FirstAsync(r => r.Id == id, ct);
        return MapRequest(request);
    }

    private async Task<Patient> ResolveRequestPatientAsync(
        int? requestedPatientId,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct)
    {
        if (isPatient)
            return await GetPatientByUserIdAsync(callerUserId, ct);

        if (!requestedPatientId.HasValue)
            throw new AppException("PatientId is required.");

        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == requestedPatientId.Value, ct)
            ?? throw new NotFoundException("Patient not found.");

        if (isAdmin)
            return patient;

        if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            if (patient.DoctorId == doctor.DoctorId)
                return patient;
        }

        throw new ForbiddenException("You are not allowed to request blood for this patient.");
    }

    private async Task<int?> ResolveRequestDoctorIdAsync(
        string callerUserId,
        bool isDoctor,
        Patient patient,
        CancellationToken ct)
    {
        if (!isDoctor)
            return null;

        var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("You are not allowed to request blood for this patient.");

        return doctor.DoctorId;
    }

    private async Task EnsureCanViewRequestAsync(
        BloodRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct)
    {
        if (isAdmin)
            return;

        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            if (request.PatientId == patient.PatientId)
                return;
        }

        if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            if (request.DoctorId == doctor.DoctorId || request.Patient.DoctorId == doctor.DoctorId)
                return;
        }

        throw new ForbiddenException("You are not allowed to access this blood request.");
    }

    private async Task<Patient> GetPatientByUserIdAsync(string userId, CancellationToken ct) =>
        await _db.Patients.Include(p => p.User).FirstOrDefaultAsync(p => p.UserId == userId, ct)
        ?? throw new ForbiddenException("Caller is not a registered patient.");

    private async Task<Doctor> GetDoctorByUserIdAsync(string userId, CancellationToken ct) =>
        await _db.Doctors.AsNoTracking().FirstOrDefaultAsync(d => d.UserId == userId, ct)
        ?? throw new ForbiddenException("Caller is not a registered doctor.");

    private async Task EnsureInventoryRowsAsync(CancellationToken ct)
    {
        var existing = await _db.BloodInventories
            .Select(i => i.BloodType)
            .ToListAsync(ct);

        var now = DateTime.UtcNow;
        foreach (var bloodType in StandardBloodTypes.Except(existing))
        {
            _db.BloodInventories.Add(new BloodInventory
            {
                BloodType = bloodType,
                AvailableUnits = 0,
                ReservedUnits = 0,
                MinimumRequiredUnits = 5,
                LastUpdatedAt = now
            });
        }

        if (_db.ChangeTracker.HasChanges())
            await _db.SaveChangesAsync(ct);
    }

    private async Task<BloodInventory> GetOrCreateInventoryAsync(string bloodType, CancellationToken ct)
    {
        var normalized = NormalizeBloodType(bloodType);
        var inventory = await _db.BloodInventories
            .FirstOrDefaultAsync(i => i.BloodType == normalized, ct);

        if (inventory != null)
            return inventory;

        inventory = new BloodInventory
        {
            BloodType = normalized,
            AvailableUnits = 0,
            ReservedUnits = 0,
            MinimumRequiredUnits = 5,
            LastUpdatedAt = DateTime.UtcNow
        };
        _db.BloodInventories.Add(inventory);
        await _db.SaveChangesAsync(ct);
        return inventory;
    }

    private void ApplyAvailableUnitsChange(
        BloodInventory inventory,
        int unitsChange,
        BloodInventoryChangeType changeType,
        string reason,
        string? userId)
    {
        var oldAvailable = inventory.AvailableUnits;
        var nextAvailable = oldAvailable + unitsChange;
        if (nextAvailable < 0)
            throw new AppException("Available blood units cannot be negative.");

        inventory.AvailableUnits = nextAvailable;
        inventory.LastUpdatedAt = DateTime.UtcNow;
        inventory.UpdatedByUserId = userId;

        _db.BloodInventoryLogs.Add(new BloodInventoryLog
        {
            BloodInventory = inventory,
            BloodType = inventory.BloodType,
            ChangeType = changeType,
            UnitsChanged = unitsChange,
            OldAvailableUnits = oldAvailable,
            NewAvailableUnits = nextAvailable,
            Reason = reason,
            CreatedAt = DateTime.UtcNow,
            CreatedByUserId = userId
        });
    }

    private void AddInventoryLog(
        BloodInventory inventory,
        int unitsChanged,
        BloodInventoryChangeType changeType,
        string reason,
        string? userId)
    {
        _db.BloodInventoryLogs.Add(new BloodInventoryLog
        {
            BloodInventory = inventory,
            BloodType = inventory.BloodType,
            ChangeType = changeType,
            UnitsChanged = unitsChanged,
            OldAvailableUnits = inventory.AvailableUnits,
            NewAvailableUnits = inventory.AvailableUnits,
            Reason = reason,
            CreatedAt = DateTime.UtcNow,
            CreatedByUserId = userId
        });
    }

    private static string NormalizeBloodType(string? value)
    {
        var normalized = value?.Trim().ToUpperInvariant();
        if (string.IsNullOrWhiteSpace(normalized) || !StandardBloodTypes.Contains(normalized))
            throw new AppException("Unsupported blood type.");

        return normalized;
    }

    private static string CleanRequired(string? value, string fieldName, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new AppException($"{fieldName} is required.");

        var trimmed = value.Trim();
        if (trimmed.Length > maxLength)
            throw new AppException($"{fieldName} must be {maxLength} characters or fewer.");

        return trimmed;
    }

    private static string? CleanOptional(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;

        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }

    private static BloodInventoryDto MapInventory(BloodInventory item) => new()
    {
        Id = item.Id,
        BloodType = item.BloodType,
        AvailableUnits = item.AvailableUnits,
        ReservedUnits = item.ReservedUnits,
        MinimumRequiredUnits = item.MinimumRequiredUnits,
        IsLowStock = item.AvailableUnits <= item.MinimumRequiredUnits,
        LastUpdatedAt = item.LastUpdatedAt
    };

    private static BloodDonationDto MapDonation(BloodDonation item) => new()
    {
        Id = item.Id,
        DonorName = item.DonorName,
        DonorPhone = item.DonorPhone,
        DonorBloodType = item.DonorBloodType,
        UnitsDonated = item.UnitsDonated,
        DonationDate = item.DonationDate,
        Notes = item.Notes,
        CreatedAt = item.CreatedAt
    };

    private static BloodRequestDto MapRequest(BloodRequest item) => new()
    {
        Id = item.Id,
        PatientId = item.PatientId,
        PatientName = item.Patient.User.FullName,
        DoctorId = item.DoctorId,
        DoctorName = item.Doctor?.User.FullName,
        RequestedBloodType = item.RequestedBloodType,
        UnitsRequested = item.UnitsRequested,
        Reason = item.Reason,
        Urgency = item.Urgency.ToString(),
        Status = item.Status.ToString(),
        RejectionReason = item.RejectionReason,
        CreatedAt = item.CreatedAt,
        UpdatedAt = item.UpdatedAt,
        FulfilledAt = item.FulfilledAt
    };
}
