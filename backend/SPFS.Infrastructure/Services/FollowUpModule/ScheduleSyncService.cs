using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.FollowUpModule;

/// <summary>
/// Builds the bundle the Flutter app uses to (re)create local
/// notifications. No Firebase / no remote push: the device schedules
/// itself.
/// </summary>
public class ScheduleSyncService : IScheduleSyncService
{
    private readonly AppDbContext _db;

    public ScheduleSyncService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<PatientScheduleSyncDto> GetForPatientAsync(int patientId, int days = 7, CancellationToken ct = default)
    {
        if (!await _db.Patients.AnyAsync(p => p.PatientId == patientId, ct))
            throw new NotFoundException("Patient not found.");

        var now = DateTime.UtcNow;
        var until = now.AddDays(Math.Max(1, days));

        var meds = await _db.MedicationDoses
            .Include(d => d.MedicationSchedule)
            .Where(d => d.PatientId == patientId
                        && d.ScheduledAt >= now
                        && d.ScheduledAt <= until)
            .OrderBy(d => d.ScheduledAt)
            .Take(500)
            .Select(d => new ScheduledMedicationDoseDto
            {
                MedicationDoseId = d.MedicationDoseId,
                MedicationScheduleId = d.MedicationScheduleId,
                MedicineName = d.MedicationSchedule.MedicineName,
                DosageAmount = d.MedicationSchedule.DosageAmount,
                ScheduledAt = d.ScheduledAt
            })
            .ToListAsync(ct);

        var bundle = new PatientScheduleSyncDto
        {
            PatientId = patientId,
            GeneratedAt = now,
            Medications = meds
        };

        // Project the next N follow-up prompts from the active plan
        var plan = await _db.Set<Domain.Entities.FollowUpPlan>()
            .Where(p => p.PatientId == patientId && p.Status == FollowUpPlanStatus.Active)
            .OrderByDescending(p => p.CreatedAt)
            .FirstOrDefaultAsync(ct);

        if (plan != null)
        {
            var step = FollowUpPlanService.IntervalFor(plan.RiskLevel);
            var t = plan.NextPromptAt ?? now;
            // generate up to 50 future prompts within the window
            for (int i = 0; i < 50 && t <= until && t <= plan.EndDate; i++)
            {
                if (t >= now)
                {
                    bundle.FollowUps.Add(new ScheduledFollowUpDto
                    {
                        FollowUpPlanId = plan.FollowUpPlanId,
                        ScheduledAt = t
                    });
                }
                t = t.Add(step);
            }
        }

        return bundle;
    }
}
