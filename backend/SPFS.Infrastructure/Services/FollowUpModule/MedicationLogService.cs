using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.FollowUpModule;

public class MedicationLogService : IMedicationLogService
{
    private readonly AppDbContext _db;
    private readonly IRiskAlertService _alerts;
    private readonly ILogger<MedicationLogService> _log;

    /// <summary>A dose stays in Pending for at most this long before the worker marks it Missed.</summary>
    private static readonly TimeSpan MissedAfter = TimeSpan.FromHours(1);

    public MedicationLogService(AppDbContext db, IRiskAlertService alerts, ILogger<MedicationLogService> log)
    {
        _db = db;
        _alerts = alerts;
        _log = log;
    }

    public async Task<MedicationLogDto> MarkAsync(int patientId, MarkMedicationCommand cmd, CancellationToken ct = default)
    {
        var dose = await _db.MedicationDoses
            .Include(d => d.MedicationSchedule)
            .FirstOrDefaultAsync(d => d.MedicationDoseId == cmd.MedicationDoseId, ct)
            ?? throw new NotFoundException("Dose not found.");

        if (dose.PatientId != patientId)
            throw new ForbiddenException();

        var log = await _db.Set<MedicationLog>()
            .FirstOrDefaultAsync(x => x.MedicationDoseId == dose.MedicationDoseId, ct);

        if (log == null)
        {
            log = new MedicationLog
            {
                PatientId = patientId,
                MedicationScheduleId = dose.MedicationScheduleId,
                MedicationDoseId = dose.MedicationDoseId,
                CreatedAt = DateTime.UtcNow
            };
            _db.Add(log);
        }

        log.Status = cmd.Status;
        log.Notes = cmd.Notes;
        log.ActedAt = DateTime.UtcNow;
        log.UpdatedAt = DateTime.UtcNow;

        // Mirror legacy flag for compatibility with the old reminder worker
        if (cmd.Status == MedicationLogStatus.Taken)
        {
            dose.Taken = true;
            dose.TakenAt = DateTime.UtcNow;
        }

        await _db.SaveChangesAsync(ct);

        return Map(log, dose.MedicationSchedule);
    }

    public async Task<IReadOnlyList<MedicationLogDto>> GetTodayForPatientAsync(int patientId, CancellationToken ct = default)
    {
        var dayStart = DateTime.UtcNow.Date;
        var dayEnd = dayStart.AddDays(1);

        var doses = await _db.MedicationDoses
            .Include(d => d.MedicationSchedule)
            .Where(d => d.PatientId == patientId && d.ScheduledAt >= dayStart && d.ScheduledAt < dayEnd)
            .OrderBy(d => d.ScheduledAt)
            .ToListAsync(ct);

        var doseIds = doses.Select(d => d.MedicationDoseId).ToList();
        var logs = await _db.Set<MedicationLog>()
            .Where(l => doseIds.Contains(l.MedicationDoseId))
            .ToListAsync(ct);

        return doses.Select(d =>
        {
            var l = logs.FirstOrDefault(x => x.MedicationDoseId == d.MedicationDoseId);
            return new MedicationLogDto
            {
                MedicationLogId = l?.MedicationLogId ?? 0,
                MedicationDoseId = d.MedicationDoseId,
                MedicationScheduleId = d.MedicationScheduleId,
                MedicineName = d.MedicationSchedule.MedicineName,
                DosageAmount = d.MedicationSchedule.DosageAmount,
                ScheduledAt = d.ScheduledAt,
                Status = l?.Status ?? MedicationLogStatus.Pending,
                ActedAt = l?.ActedAt,
                Notes = l?.Notes
            };
        }).ToList();
    }

    public async Task<IReadOnlyList<MedicationLogDto>> GetHistoryAsync(int patientId, int take = 100, CancellationToken ct = default)
    {
        var rows = await _db.Set<MedicationLog>()
            .Include(l => l.MedicationSchedule)
            .Include(l => l.MedicationDose)
            .Where(l => l.PatientId == patientId)
            .OrderByDescending(l => l.MedicationDose.ScheduledAt)
            .Take(take)
            .ToListAsync(ct);

        return rows.Select(l => new MedicationLogDto
        {
            MedicationLogId = l.MedicationLogId,
            MedicationDoseId = l.MedicationDoseId,
            MedicationScheduleId = l.MedicationScheduleId,
            MedicineName = l.MedicationSchedule.MedicineName,
            DosageAmount = l.MedicationSchedule.DosageAmount,
            ScheduledAt = l.MedicationDose.ScheduledAt,
            Status = l.Status,
            ActedAt = l.ActedAt,
            Notes = l.Notes
        }).ToList();
    }

    public async Task<MedicationAdherenceSummaryDto> GetSummaryAsync(int patientId, int days = 7, CancellationToken ct = default)
    {
        var since = DateTime.UtcNow.AddDays(-Math.Abs(days));

        var doses = await _db.MedicationDoses
            .Where(d => d.PatientId == patientId && d.ScheduledAt >= since)
            .ToListAsync(ct);

        var doseIds = doses.Select(d => d.MedicationDoseId).ToList();
        var logs = await _db.Set<MedicationLog>()
            .Where(l => doseIds.Contains(l.MedicationDoseId))
            .ToListAsync(ct);

        int taken=0, skipped=0, delayed=0, missed=0, pending=0;
        foreach (var d in doses)
        {
            var l = logs.FirstOrDefault(x => x.MedicationDoseId == d.MedicationDoseId);
            switch (l?.Status ?? MedicationLogStatus.Pending)
            {
                case MedicationLogStatus.Taken: taken++; break;
                case MedicationLogStatus.Skipped: skipped++; break;
                case MedicationLogStatus.Delayed: delayed++; break;
                case MedicationLogStatus.Missed: missed++; break;
                default: pending++; break;
            }
        }

        var actionable = doses.Count - pending;
        var pct = actionable > 0 ? (double)taken * 100.0 / actionable : 0.0;

        return new MedicationAdherenceSummaryDto
        {
            PatientId = patientId,
            TotalDoses = doses.Count,
            Taken = taken, Skipped = skipped, Delayed = delayed, Missed = missed, Pending = pending,
            AdherencePercent = Math.Round(pct, 1)
        };
    }

    public async Task<int> ProcessMissedDosesAsync(CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;
        var cutoff = now - MissedAfter;

        // Doses already past cutoff with no log row at all
        var orphanedDoses = await _db.MedicationDoses
            .Where(d => d.ScheduledAt <= cutoff
                        && !d.Taken
                        && !_db.Set<MedicationLog>().Any(l => l.MedicationDoseId == d.MedicationDoseId))
            .Take(200)
            .ToListAsync(ct);

        foreach (var d in orphanedDoses)
        {
            _db.Add(new MedicationLog
            {
                PatientId = d.PatientId,
                MedicationScheduleId = d.MedicationScheduleId,
                MedicationDoseId = d.MedicationDoseId,
                Status = MedicationLogStatus.Missed,
                CreatedAt = now,
                UpdatedAt = now
            });
        }

        // Logs still Pending past cutoff → Missed
        var stale = await _db.Set<MedicationLog>()
            .Include(l => l.MedicationDose)
            .Where(l => l.Status == MedicationLogStatus.Pending && l.MedicationDose.ScheduledAt <= cutoff)
            .Take(200)
            .ToListAsync(ct);
        foreach (var l in stale)
        {
            l.Status = MedicationLogStatus.Missed;
            l.UpdatedAt = now;
        }

        if (orphanedDoses.Count + stale.Count > 0)
        {
            await _db.SaveChangesAsync(ct);
            _log.LogInformation("MedicationLog worker: {Orphan} new + {Stale} stale → Missed.", orphanedDoses.Count, stale.Count);
        }

        // Check 2+ missed today per patient → alert
        var dayStart = now.Date;
        var todays = await _db.Set<MedicationLog>()
            .Include(l => l.MedicationDose)
            .Where(l => l.Status == MedicationLogStatus.Missed && l.MedicationDose.ScheduledAt >= dayStart)
            .ToListAsync(ct);

        foreach (var grp in todays.GroupBy(l => l.PatientId))
        {
            if (grp.Count() < 2) continue;

            // Skip if we already raised one today for this patient
            var alreadyAlerted = await _db.Set<RiskAlert>().AnyAsync(a =>
                a.PatientId == grp.Key
                && a.Type == AlertType.MissedMedication
                && a.RaisedAt >= dayStart, ct);
            if (alreadyAlerted) continue;

            await _alerts.RaiseAsync(grp.Key, AlertType.MissedMedication, AlertSeverity.Warning,
                RiskLevel.Moderate,
                $"Patient missed {grp.Count()} doses today.",
                ct: ct);
        }

        return orphanedDoses.Count + stale.Count;
    }

    private static MedicationLogDto Map(MedicationLog l, MedicationSchedule sch) => new()
    {
        MedicationLogId = l.MedicationLogId,
        MedicationDoseId = l.MedicationDoseId,
        MedicationScheduleId = l.MedicationScheduleId,
        MedicineName = sch.MedicineName,
        DosageAmount = sch.DosageAmount,
        ScheduledAt = l.MedicationDose?.ScheduledAt ?? default,
        Status = l.Status,
        ActedAt = l.ActedAt,
        Notes = l.Notes
    };
}
