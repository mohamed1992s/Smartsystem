using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class PrescriptionService : IPrescriptionService
{
    private readonly AppDbContext _db;
    private readonly IMedicationScheduleExpander _expander;
    private readonly INotificationSender _notifications;

    public PrescriptionService(
        AppDbContext db,
        IMedicationScheduleExpander expander,
        INotificationSender notifications)
    {
        _db = db;
        _expander = expander;
        _notifications = notifications;
    }

    public async Task<int> CreateAsync(string doctorUserId, CreatePrescriptionCommand command)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == doctorUserId)
            ?? throw new ForbiddenException("Caller is not a registered doctor.");

        var patient = await _db.Patients
            .FirstOrDefaultAsync(p => p.PatientId == command.PatientId)
            ?? throw new NotFoundException($"Patient #{command.PatientId} not found.");

        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("This patient is not assigned to you.");

        foreach (var m in command.Medications)
        {
            if (m.EndDate.Date < m.StartDate.Date)
                throw new AppException($"'{m.MedicineName}': end date must be on/after start date.");
        }

        var prescription = new Prescription
        {
            DoctorId = doctor.DoctorId,
            PatientId = patient.PatientId,
            IssuedAt = DateTime.UtcNow,
            Notes = command.Notes
        };

        foreach (var item in command.Medications)
        {
            var schedule = new MedicationSchedule
            {
                MedicineName = item.MedicineName,
                DosageAmount = item.DosageAmount,
                TimesPerDay = item.TimesPerDay,
                StartDate = DateTime.SpecifyKind(item.StartDate.Date, DateTimeKind.Utc),
                EndDate = DateTime.SpecifyKind(item.EndDate.Date, DateTimeKind.Utc),
                Notes = item.Notes
            };

            // Extract structured intake times → MedicationDose rows.
            var times = _expander.Expand(item.TimesPerDay, schedule.StartDate, schedule.EndDate);
            foreach (var t in times)
            {
                schedule.Doses.Add(new MedicationDose
                {
                    PatientId = patient.PatientId,
                    ScheduledAt = t,
                    ReminderSent = false,
                    Taken = false
                });
            }

            prescription.Medications.Add(schedule);
        }

        _db.Prescriptions.Add(prescription);
        await _db.SaveChangesAsync();

        // Notify patient about new prescription.
        await _notifications.SendAsync(
            patient.UserId,
            NotificationType.General,
            "New prescription issued",
            $"Your doctor issued a new prescription with {prescription.Medications.Count} medicine(s).",
            payloadJson: $"{{\"prescriptionId\":{prescription.PrescriptionId}}}");

        return prescription.PrescriptionId;
    }

    public async Task<PrescriptionDto> GetByIdAsync(string callerUserId, int prescriptionId)
    {
        var prescription = await BaseQuery()
            .FirstOrDefaultAsync(p => p.PrescriptionId == prescriptionId)
            ?? throw new NotFoundException($"Prescription #{prescriptionId} not found.");

        await EnsureCallerCanReadPatientAsync(callerUserId, prescription.PatientId);
        return Map(prescription);
    }

    public async Task<IReadOnlyList<PrescriptionDto>> GetForPatientAsync(string callerUserId, int patientId)
    {
        await EnsureCallerCanReadPatientAsync(callerUserId, patientId);

        var rows = await BaseQuery()
            .Where(p => p.PatientId == patientId)
            .OrderByDescending(p => p.IssuedAt)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<IReadOnlyList<PrescriptionDto>> GetMyPrescriptionsAsync(string patientUserId)
    {
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        var rows = await BaseQuery()
            .Where(p => p.PatientId == patient.PatientId)
            .OrderByDescending(p => p.IssuedAt)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    private IQueryable<Prescription> BaseQuery() =>
        _db.Prescriptions
            .AsNoTracking()
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .Include(p => p.Medications).ThenInclude(m => m.Doses);

    private async Task EnsureCallerCanReadPatientAsync(string userId, int patientId)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == userId);
        if (doctor != null)
        {
            var owns = await _db.Patients.AnyAsync(p => p.PatientId == patientId && p.DoctorId == doctor.DoctorId);
            if (owns) return;
        }

        var family = await _db.FamilyMembers.FirstOrDefaultAsync(f => f.UserId == userId);
        if (family != null && family.PatientId == patientId) return;

        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.UserId == userId);
        if (patient != null && patient.PatientId == patientId) return;

        throw new ForbiddenException("You are not allowed to read this patient's prescriptions.");
    }

    private static PrescriptionDto Map(Prescription p) => new()
    {
        PrescriptionId = p.PrescriptionId,
        DoctorId = p.DoctorId,
        PatientId = p.PatientId,
        PatientName = p.Patient.User.FullName,
        IssuedAt = p.IssuedAt,
        Notes = p.Notes,
        Medications = p.Medications.Select(m => new MedicationScheduleDto
        {
            MedicationScheduleId = m.MedicationScheduleId,
            MedicineName = m.MedicineName,
            DosageAmount = m.DosageAmount,
            TimesPerDay = m.TimesPerDay,
            StartDate = m.StartDate,
            EndDate = m.EndDate,
            Notes = m.Notes,
            ScheduledTimes = m.Doses
                .OrderBy(d => d.ScheduledAt)
                .Select(d => d.ScheduledAt)
                .ToList()
        }).ToList()
    };
}
