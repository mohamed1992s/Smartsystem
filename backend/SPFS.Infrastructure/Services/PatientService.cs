using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

/// <summary>
/// Patient profile + dashboard reads. Hosts the
/// 📂 PATIENT PROFILE / 📅 BOOK APPOINTMENTS support data.
/// </summary>
public class PatientService : IPatientService
{
    private readonly AppDbContext _db;
    private readonly UserManager<ApplicationUser> _userManager;

    public PatientService(AppDbContext db, UserManager<ApplicationUser> userManager)
    {
        _db = db;
        _userManager = userManager;
    }

    public async Task<IReadOnlyList<DoctorListItemDto>> GetAvailableDoctorsAsync(string? specialty = null)
    {
        var query = _db.Doctors
            .AsNoTracking()
            .Include(d => d.User)
            .Where(d => d.User.IsActive);

        if (!string.IsNullOrWhiteSpace(specialty))
        {
            var normalized = specialty.Trim().ToLowerInvariant();
            query = query.Where(d => d.Specialization.Trim().ToLower() == normalized);
        }

        return await query
            .OrderBy(d => d.User.FullName)
            .Select(d => new DoctorListItemDto
            {
                DoctorId = d.DoctorId,
                FullName = d.User.FullName,
                Specialization = d.Specialization,
                Specialty = d.Specialization
            })
            .ToListAsync();
    }

    public async Task<PatientProfileDto> GetMyProfileAsync(string patientUserId)
    {
        var patient = await _db.Patients
            .AsNoTracking()
            .Include(p => p.User)
            .Include(p => p.Doctor).ThenInclude(d => d.User)
            .FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        var hasActiveEmergency = await _db.EmergencyAlerts
            .AnyAsync(e => e.PatientId == patient.PatientId && !e.Acknowledged);

        return new PatientProfileDto
        {
            PatientId = patient.PatientId,
            FullName = patient.User.FullName,
            Email = patient.User.Email ?? string.Empty,
            PhoneNumber = patient.PhoneNumber,
            Avatar = patient.User.AvatarUrl,
            AvatarUrl = patient.User.AvatarUrl,
            Gender = patient.Gender,
            DateOfBirth = patient.DateOfBirth,
            DischargeDate = patient.DischargeDate,
            Diagnosis = patient.Diagnosis,
            ConditionLevel = patient.ConditionLevel,
            DoctorId = patient.DoctorId,
            DoctorName = patient.Doctor.User.FullName,
            DoctorSpecialization = patient.Doctor.Specialization,
            DoctorSpecialty = patient.Doctor.Specialization,
            LastFollowUpAt = patient.LastFollowUpAt,
            NextFollowUpAt = patient.NextFollowUpAt,
            HasActiveEmergency = hasActiveEmergency
        };
    }

    public async Task<IReadOnlyList<MedicationScheduleItemDto>> GetMyMedicationScheduleAsync(
        string patientUserId, DateTime? from = null, DateTime? to = null)
    {
        var patient = await _db.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        // Default window: today → next 7 days, in UTC.
        var now = DateTime.UtcNow;
        var fromUtc = from ?? now.Date;
        var toUtc = to ?? fromUtc.AddDays(7);

        return await _db.MedicationDoses
            .AsNoTracking()
            .Include(d => d.MedicationSchedule)
            .Where(d => d.PatientId == patient.PatientId
                        && d.ScheduledAt >= fromUtc
                        && d.ScheduledAt <= toUtc)
            .OrderBy(d => d.ScheduledAt)
            .Select(d => new MedicationScheduleItemDto
            {
                MedicationDoseId = d.MedicationDoseId,
                MedicationScheduleId = d.MedicationScheduleId,
                PrescriptionId = d.MedicationSchedule.PrescriptionId,
                MedicineName = d.MedicationSchedule.MedicineName,
                DosageAmount = d.MedicationSchedule.DosageAmount,
                ScheduledAt = d.ScheduledAt,
                ReminderSent = d.ReminderSent,
                Taken = d.Taken,
                TakenAt = d.TakenAt
            })
            .ToListAsync();
    }

    public async Task<IReadOnlyList<PatientResponseHistoryDto>> GetMyResponsesAsync(
        string patientUserId, int take = 100)
    {
        if (take <= 0 || take > 500) take = 100;

        var patient = await _db.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        return await _db.PatientResponses
            .AsNoTracking()
            .Where(r => r.PatientId == patient.PatientId)
            .OrderByDescending(r => r.SubmittedAt)
            .Take(take)
            .Select(r => new PatientResponseHistoryDto
            {
                PatientResponseId = r.PatientResponseId,
                Status = r.Status,
                Comment = r.Comment,
                SubmittedAt = r.SubmittedAt,
                Processed = r.Processed
            })
            .ToListAsync();
    }
}
