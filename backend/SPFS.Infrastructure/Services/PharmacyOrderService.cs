using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Pharmacy;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class PharmacyOrderService : IPharmacyOrderService
{
    private readonly AppDbContext _db;
    private readonly UserManager<ApplicationUser> _userManager;

    public PharmacyOrderService(AppDbContext db, UserManager<ApplicationUser> userManager)
    {
        _db = db;
        _userManager = userManager;
    }

    public async Task<int> CreateOrderAsync(string callerUserId, CreatePharmacyOrderRequest request)
    {
        if (request.Items.Count == 0)
            throw new AppException("At least one medicine is required.");

        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == request.PatientId)
            ?? throw new NotFoundException($"Patient #{request.PatientId} not found.");

        var caller = await GetCallerContextAsync(callerUserId);
        EnsureCanCreateForPatient(caller, patient);

        Prescription? prescription = null;
        if (request.PrescriptionId.HasValue)
        {
            prescription = await _db.Prescriptions
                .Include(p => p.Medications)
                .FirstOrDefaultAsync(p => p.PrescriptionId == request.PrescriptionId.Value)
                ?? throw new NotFoundException($"Prescription #{request.PrescriptionId.Value} not found.");

            if (prescription.PatientId != patient.PatientId)
                throw new AppException("Prescription does not belong to the selected patient.");
        }

        var groupedItems = request.Items
            .GroupBy(i => i.MedicineId)
            .Select(g => new CreatePharmacyOrderItemRequest
            {
                MedicineId = g.Key,
                Quantity = g.Sum(x => x.Quantity)
            })
            .ToList();

        if (groupedItems.Any(i => i.Quantity <= 0))
            throw new AppException("Medicine quantities must be greater than zero.");

        var medicineIds = groupedItems.Select(i => i.MedicineId).ToList();
        var medicines = await _db.Medicines
            .Include(m => m.Category)
            .Where(m => medicineIds.Contains(m.Id))
            .ToListAsync();

        if (medicines.Count != medicineIds.Count)
            throw new NotFoundException("One or more medicines were not found.");

        ValidateMedicinesForOrdering(groupedItems, medicines);
        ValidatePrescriptionRequirement(caller, groupedItems, medicines, prescription);

        var order = new PharmacyOrder
        {
            PatientId = patient.PatientId,
            DoctorId = prescription?.DoctorId ?? caller.Doctor?.DoctorId ?? patient.DoctorId,
            PrescriptionId = prescription?.PrescriptionId,
            Status = PharmacyOrderStatus.Pending,
            Notes = request.Notes?.Trim() ?? string.Empty,
            CreatedAt = DateTime.UtcNow
        };

        foreach (var requestItem in groupedItems)
        {
            var medicine = medicines.First(m => m.Id == requestItem.MedicineId);
            var itemTotal = medicine.Price * requestItem.Quantity;

            order.Items.Add(new PharmacyOrderItem
            {
                MedicineId = medicine.Id,
                Quantity = requestItem.Quantity,
                UnitPrice = medicine.Price,
                TotalPrice = itemTotal
            });
            order.TotalPrice += itemTotal;
        }

        _db.PharmacyOrders.Add(order);
        await _db.SaveChangesAsync();
        return order.Id;
    }

    public async Task<int> CreateOrderFromPrescriptionAsync(string callerUserId, int prescriptionId)
    {
        var prescription = await _db.Prescriptions
            .Include(p => p.Medications)
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .FirstOrDefaultAsync(p => p.PrescriptionId == prescriptionId)
            ?? throw new NotFoundException($"Prescription #{prescriptionId} not found.");

        var caller = await GetCallerContextAsync(callerUserId);
        EnsureCanReadPatient(caller, prescription.Patient);

        var today = DateTime.UtcNow.Date;
        var activeMedicationNames = prescription.Medications
            .Where(m => m.StartDate.Date <= today && m.EndDate.Date >= today)
            .Select(m => m.MedicineName)
            .Where(m => !string.IsNullOrWhiteSpace(m))
            .ToList();

        if (activeMedicationNames.Count == 0)
            throw new AppException("Prescription does not contain active medications.");

        var activeMedicines = await _db.Medicines
            .Include(m => m.Category)
            .Where(m => m.IsActive && m.Category.IsActive)
            .ToListAsync();

        var quantities = new Dictionary<int, int>();
        foreach (var medicationName in activeMedicationNames)
        {
            var medicine = activeMedicines.FirstOrDefault(m => NameMatches(medicationName, m));
            if (medicine == null) continue;

            quantities[medicine.Id] = quantities.TryGetValue(medicine.Id, out var quantity)
                ? quantity + 1
                : 1;
        }

        if (quantities.Count == 0)
            throw new AppException("No active pharmacy medicines matched this prescription.");

        return await CreateOrderAsync(callerUserId, new CreatePharmacyOrderRequest
        {
            PatientId = prescription.PatientId,
            PrescriptionId = prescription.PrescriptionId,
            Notes = "Created from prescription.",
            Items = quantities
                .Select(x => new CreatePharmacyOrderItemRequest
                {
                    MedicineId = x.Key,
                    Quantity = x.Value
                })
                .ToList()
        });
    }

    public async Task<PharmacyOrderDto> GetOrderByIdAsync(string callerUserId, int orderId)
    {
        var order = await OrderQuery()
            .FirstOrDefaultAsync(o => o.Id == orderId)
            ?? throw new NotFoundException($"Pharmacy order #{orderId} not found.");

        var caller = await GetCallerContextAsync(callerUserId);
        EnsureCanReadOrder(caller, order);
        return Map(order);
    }

    public async Task<IReadOnlyList<PharmacyOrderDto>> GetPatientOrdersAsync(
        string callerUserId,
        int patientId)
    {
        var patient = await _db.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.PatientId == patientId)
            ?? throw new NotFoundException($"Patient #{patientId} not found.");

        var caller = await GetCallerContextAsync(callerUserId);
        EnsureCanReadPatient(caller, patient);

        var orders = await OrderQuery()
            .Where(o => o.PatientId == patientId)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();

        return orders.Select(Map).ToList();
    }

    public async Task<IReadOnlyList<PharmacyOrderDto>> GetAllOrdersAsync()
    {
        var orders = await OrderQuery()
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();

        return orders.Select(Map).ToList();
    }

    public async Task<IReadOnlyList<PharmacyOrderDto>> GetOrdersByStatusAsync(PharmacyOrderStatus status)
    {
        var orders = await OrderQuery()
            .Where(o => o.Status == status)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();

        return orders.Select(Map).ToList();
    }

    public async Task<PharmacyOrderDto> UpdateStatusAsync(
        string callerUserId,
        int orderId,
        PharmacyOrderStatus status,
        string? rejectionReason)
    {
        var order = await TrackedOrderQuery()
            .FirstOrDefaultAsync(o => o.Id == orderId)
            ?? throw new NotFoundException($"Pharmacy order #{orderId} not found.");

        if (order.Status == PharmacyOrderStatus.Completed && status != PharmacyOrderStatus.Completed)
            throw new AppException("Completed pharmacy orders cannot be changed.");

        if (status == PharmacyOrderStatus.Rejected && string.IsNullOrWhiteSpace(rejectionReason))
            throw new AppException("Rejection reason is required when rejecting an order.");

        if (status == PharmacyOrderStatus.Completed && order.Status != PharmacyOrderStatus.Completed)
            CompleteOrder(order, callerUserId);

        order.Status = status;
        order.RejectionReason = status == PharmacyOrderStatus.Rejected
            ? rejectionReason?.Trim()
            : null;
        order.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync();

        var updated = await OrderQuery().FirstAsync(o => o.Id == orderId);
        return Map(updated);
    }

    public async Task CancelOrderAsync(string callerUserId, int orderId)
    {
        var order = await TrackedOrderQuery()
            .FirstOrDefaultAsync(o => o.Id == orderId)
            ?? throw new NotFoundException($"Pharmacy order #{orderId} not found.");

        var caller = await GetCallerContextAsync(callerUserId);
        EnsureCanCancelOrder(caller, order);

        if (order.Status != PharmacyOrderStatus.Pending)
            throw new AppException("Only pending pharmacy orders can be cancelled.");

        order.Status = PharmacyOrderStatus.Cancelled;
        order.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();
    }

    private void CompleteOrder(PharmacyOrder order, string callerUserId)
    {
        foreach (var item in order.Items)
        {
            if (item.Quantity > item.Medicine.StockQuantity)
            {
                throw new AppException(
                    $"{item.Medicine.NameEn} has only {item.Medicine.StockQuantity} item(s) in stock.");
            }
        }

        foreach (var item in order.Items)
        {
            var oldQuantity = item.Medicine.StockQuantity;
            var newQuantity = oldQuantity - item.Quantity;
            item.Medicine.StockQuantity = newQuantity;
            item.Medicine.UpdatedAt = DateTime.UtcNow;

            _db.MedicineStockLogs.Add(new MedicineStockLog
            {
                MedicineId = item.MedicineId,
                ChangeType = MedicineStockChangeType.OrderCompleted,
                QuantityChanged = -item.Quantity,
                OldQuantity = oldQuantity,
                NewQuantity = newQuantity,
                Reason = $"Pharmacy order #{order.Id} completed.",
                CreatedAt = DateTime.UtcNow,
                CreatedByUserId = callerUserId
            });
        }
    }

    private static void ValidateMedicinesForOrdering(
        IReadOnlyList<CreatePharmacyOrderItemRequest> items,
        IReadOnlyList<Medicine> medicines)
    {
        foreach (var item in items)
        {
            var medicine = medicines.First(m => m.Id == item.MedicineId);
            if (!medicine.IsActive || !medicine.Category.IsActive)
                throw new AppException($"{medicine.NameEn} is not available.");

            if (item.Quantity > medicine.StockQuantity)
            {
                throw new AppException(
                    $"{medicine.NameEn} has only {medicine.StockQuantity} item(s) in stock.");
            }
        }
    }

    private static void ValidatePrescriptionRequirement(
        CallerContext caller,
        IReadOnlyList<CreatePharmacyOrderItemRequest> items,
        IReadOnlyList<Medicine> medicines,
        Prescription? prescription)
    {
        var prescriptionRequired = items
            .Select(i => medicines.First(m => m.Id == i.MedicineId))
            .Where(m => m.RequiresPrescription)
            .ToList();

        if (prescriptionRequired.Count == 0) return;
        if (caller.Doctor != null || caller.IsAdmin) return;

        if (prescription == null)
            throw new AppException("This order contains medicine that requires a prescription.");

        var today = DateTime.UtcNow.Date;
        foreach (var medicine in prescriptionRequired)
        {
            var listed = prescription.Medications.Any(m =>
                m.StartDate.Date <= today
                && m.EndDate.Date >= today
                && NameMatches(m.MedicineName, medicine));

            if (!listed)
                throw new AppException($"{medicine.NameEn} is not listed in the active prescription.");
        }
    }

    private IQueryable<PharmacyOrder> OrderQuery() => _db.PharmacyOrders
        .AsNoTracking()
        .Include(o => o.Patient).ThenInclude(p => p.User)
        .Include(o => o.Doctor).ThenInclude(d => d!.User)
        .Include(o => o.Items).ThenInclude(i => i.Medicine);

    private IQueryable<PharmacyOrder> TrackedOrderQuery() => _db.PharmacyOrders
        .Include(o => o.Patient).ThenInclude(p => p.User)
        .Include(o => o.Doctor).ThenInclude(d => d!.User)
        .Include(o => o.Items).ThenInclude(i => i.Medicine);

    private async Task<CallerContext> GetCallerContextAsync(string callerUserId)
    {
        var patient = await _db.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == callerUserId);

        var doctor = await _db.Doctors
            .AsNoTracking()
            .FirstOrDefaultAsync(d => d.UserId == callerUserId);

        var user = await _userManager.FindByIdAsync(callerUserId);
        var isAdmin = user != null
                      && await _userManager.IsInRoleAsync(user, RoleNames.ServiceManagement);

        return new CallerContext(patient, doctor, isAdmin);
    }

    private static void EnsureCanCreateForPatient(CallerContext caller, Patient patient)
    {
        if (caller.IsAdmin) return;
        if (caller.Patient?.PatientId == patient.PatientId) return;
        if (caller.Doctor != null && patient.DoctorId == caller.Doctor.DoctorId) return;

        throw new ForbiddenException("You are not allowed to create an order for this patient.");
    }

    private static void EnsureCanReadPatient(CallerContext caller, Patient patient)
    {
        if (caller.IsAdmin) return;
        if (caller.Patient?.PatientId == patient.PatientId) return;
        if (caller.Doctor != null && patient.DoctorId == caller.Doctor.DoctorId) return;

        throw new ForbiddenException("You are not allowed to view this patient's pharmacy orders.");
    }

    private static void EnsureCanReadOrder(CallerContext caller, PharmacyOrder order)
    {
        if (caller.IsAdmin) return;
        if (caller.Patient?.PatientId == order.PatientId) return;
        if (caller.Doctor != null && order.Patient.DoctorId == caller.Doctor.DoctorId) return;

        throw new ForbiddenException("You are not allowed to view this pharmacy order.");
    }

    private static void EnsureCanCancelOrder(CallerContext caller, PharmacyOrder order)
    {
        if (caller.IsAdmin) return;
        if (caller.Patient?.PatientId == order.PatientId) return;

        throw new ForbiddenException("You are not allowed to cancel this pharmacy order.");
    }

    private static bool NameMatches(string prescriptionMedicineName, Medicine medicine)
    {
        return NamesClose(prescriptionMedicineName, medicine.NameEn)
               || NamesClose(prescriptionMedicineName, medicine.NameAr);
    }

    private static bool NamesClose(string source, string target)
    {
        if (string.IsNullOrWhiteSpace(source) || string.IsNullOrWhiteSpace(target))
            return false;

        var sourceTrimmed = source.Trim();
        var targetTrimmed = target.Trim();

        return sourceTrimmed.Equals(targetTrimmed, StringComparison.OrdinalIgnoreCase)
               || sourceTrimmed.Contains(targetTrimmed, StringComparison.OrdinalIgnoreCase)
               || targetTrimmed.Contains(sourceTrimmed, StringComparison.OrdinalIgnoreCase);
    }

    private static PharmacyOrderDto Map(PharmacyOrder order) => new()
    {
        Id = order.Id,
        PatientId = order.PatientId,
        PatientName = order.Patient.User.FullName,
        DoctorId = order.DoctorId,
        DoctorName = order.Doctor?.User.FullName ?? string.Empty,
        DoctorSpecialization = order.Doctor?.Specialization ?? string.Empty,
        DoctorSpecialty = order.Doctor?.Specialization ?? string.Empty,
        PrescriptionId = order.PrescriptionId,
        Status = order.Status,
        TotalPrice = order.TotalPrice,
        Notes = order.Notes,
        RejectionReason = order.RejectionReason,
        CreatedAt = order.CreatedAt,
        UpdatedAt = order.UpdatedAt,
        Items = order.Items
            .OrderBy(i => i.Medicine.NameEn)
            .Select(i => new PharmacyOrderItemDto
            {
                MedicineId = i.MedicineId,
                MedicineNameEn = i.Medicine.NameEn,
                MedicineNameAr = i.Medicine.NameAr,
                Quantity = i.Quantity,
                UnitPrice = i.UnitPrice,
                TotalPrice = i.TotalPrice
            })
            .ToList()
    };

    private sealed record CallerContext(Patient? Patient, Doctor? Doctor, bool IsAdmin);
}
