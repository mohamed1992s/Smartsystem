using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class DoctorService : IDoctorService
{
    private readonly AppDbContext _db;
    private readonly IFollowUpScheduler _scheduler;

    public DoctorService(AppDbContext db, IFollowUpScheduler scheduler)
    {
        _db = db;
        _scheduler = scheduler;
    }

    public async Task<DoctorProfileDto> GetMyProfileAsync(string doctorUserId)
    {
        var doctor = await _db.Doctors
            .AsNoTracking()
            .Include(d => d.User)
            .FirstOrDefaultAsync(d => d.UserId == doctorUserId)
            ?? throw new ForbiddenException("Caller is not a registered doctor.");

        return new DoctorProfileDto
        {
            DoctorId = doctor.DoctorId,
            FullName = doctor.User.FullName,
            Email = doctor.User.Email ?? string.Empty,
            PhoneNumber = doctor.PhoneNumber,
            Specialization = doctor.Specialization,
            Specialty = doctor.Specialization,
            Avatar = doctor.User.AvatarUrl,
            AvatarUrl = doctor.User.AvatarUrl
        };
    }

    public async Task<IReadOnlyList<DoctorPatientSummaryDto>> GetMyPatientsAsync(string doctorUserId)
    {
        var doctor = await GetDoctorByUserIdAsync(doctorUserId);

        return await _db.Patients
            .AsNoTracking()
            .Where(p => p.DoctorId == doctor.DoctorId)
            .Include(p => p.User)
            .OrderBy(p => p.User.FullName)
            .Select(p => Map(p))
            .ToListAsync();
    }

    public async Task<DoctorPatientSummaryDto> GetPatientAsync(string doctorUserId, int patientId)
    {
        var doctor = await GetDoctorByUserIdAsync(doctorUserId);

        var patient = await _db.Patients
            .AsNoTracking()
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == patientId)
            ?? throw new NotFoundException($"Patient #{patientId} not found.");

        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("This patient is not assigned to you.");

        return Map(patient);
    }

    public async Task SetConditionLevelAsync(string doctorUserId, SetConditionLevelCommand command)
    {
        var doctor = await GetDoctorByUserIdAsync(doctorUserId);

        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.PatientId == command.PatientId)
            ?? throw new NotFoundException($"Patient #{command.PatientId} not found.");

        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("This patient is not assigned to you.");

        patient.ConditionLevel = command.ConditionLevel;

        if (!string.IsNullOrWhiteSpace(command.Notes))
        {
            _db.FollowUpRecords.Add(new FollowUpRecord
            {
                PatientId = patient.PatientId,
                DoctorId = doctor.DoctorId,
                Date = DateTime.UtcNow,
                Notes = command.Notes!,
                Status = Domain.Enums.FollowUpStatus.Active,
                IsVisibleToFamily = false
            });
        }

        await _db.SaveChangesAsync();

        // Re-arm the auto follow-up cadence based on the new condition.
        await _scheduler.RescheduleAsync(patient.PatientId);
    }

    private async Task<Doctor> GetDoctorByUserIdAsync(string userId)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == userId);
        if (doctor == null)
            throw new ForbiddenException("Caller is not a registered doctor.");
        return doctor;
    }

    private static DoctorPatientSummaryDto Map(Patient p) => new()
    {
        PatientId = p.PatientId,
        FullName = p.User.FullName,
        Email = p.User.Email ?? string.Empty,
        PhoneNumber = p.PhoneNumber,
        Gender = p.Gender,
        DateOfBirth = p.DateOfBirth,
        DischargeDate = p.DischargeDate,
        Diagnosis = p.Diagnosis,
        ConditionLevel = p.ConditionLevel,
        NextFollowUpAt = p.NextFollowUpAt,
        LastFollowUpAt = p.LastFollowUpAt
    };
}
