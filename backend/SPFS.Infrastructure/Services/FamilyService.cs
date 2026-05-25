using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Family;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class FamilyService : IFamilyService
{
    private readonly AppDbContext _db;
    private readonly IPrescriptionService _prescriptions;
    private readonly IAppointmentService _appointments;
    private readonly IPatientFollowUpService _followUp;

    public FamilyService(
        AppDbContext db,
        IPrescriptionService prescriptions,
        IAppointmentService appointments,
        IPatientFollowUpService followUp)
    {
        _db = db;
        _prescriptions = prescriptions;
        _appointments = appointments;
        _followUp = followUp;
    }

    public async Task<FamilyPatientViewDto> GetLinkedPatientAsync(string familyUserId)
    {
        var family = await GetFamilyAsync(familyUserId);

        var patient = await _db.Patients
            .AsNoTracking()
            .Include(p => p.User)
            .Include(p => p.Doctor).ThenInclude(d => d.User)
            .FirstOrDefaultAsync(p => p.PatientId == family.PatientId)
            ?? throw new NotFoundException("Linked patient was not found.");

        var hasActiveEmergency = await _db.EmergencyAlerts
            .AnyAsync(e => e.PatientId == patient.PatientId && !e.Acknowledged);

        return new FamilyPatientViewDto
        {
            PatientId = patient.PatientId,
            FullName = patient.User.FullName,
            PhoneNumber = patient.PhoneNumber,
            DoctorName = patient.Doctor.User.FullName,
            DoctorSpecialization = patient.Doctor.Specialization,
            DoctorSpecialty = patient.Doctor.Specialization,
            Diagnosis = patient.Diagnosis,
            ConditionLevel = patient.ConditionLevel,
            LastFollowUpAt = patient.LastFollowUpAt,
            NextFollowUpAt = patient.NextFollowUpAt,
            HasActiveEmergency = hasActiveEmergency
        };
    }

    public async Task<IReadOnlyList<PrescriptionDto>> GetLinkedPatientPrescriptionsAsync(string familyUserId)
    {
        var family = await GetFamilyAsync(familyUserId);
        return await _prescriptions.GetForPatientAsync(familyUserId, family.PatientId);
    }

    public async Task<IReadOnlyList<AppointmentDto>> GetLinkedPatientAppointmentsAsync(string familyUserId)
    {
        var family = await GetFamilyAsync(familyUserId);
        return await _appointments.GetForPatientByIdAsync(familyUserId, family.PatientId);
    }

    public async Task<IReadOnlyList<PatientResponseHistoryDto>> GetLinkedPatientResponsesAsync(
        string familyUserId, int take = 100)
    {
        if (take <= 0 || take > 500) take = 100;

        var family = await GetFamilyAsync(familyUserId);

        return await _db.PatientResponses
            .AsNoTracking()
            .Where(r => r.PatientId == family.PatientId)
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

    public async Task SubmitPatientStatusAsync(string familyUserId, SubmitPatientResponseCommand command)
    {
        var family = await GetFamilyAsync(familyUserId);
        await _followUp.SubmitResponseForPatientAsync(family.PatientId, command);
    }

    private async Task<Domain.Entities.FamilyMember> GetFamilyAsync(string familyUserId) =>
        await _db.FamilyMembers
            .AsNoTracking()
            .FirstOrDefaultAsync(f => f.UserId == familyUserId)
        ?? throw new ForbiddenException("Caller is not a registered family member.");
}
