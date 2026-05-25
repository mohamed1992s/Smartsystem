using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

/// <summary>
/// Implements the cadence rules:
///   Stable  → every 7 days
///   Medium  → every 3 days
///   Critical→ every 1 day
/// </summary>
public class FollowUpScheduler : IFollowUpScheduler
{
    private readonly AppDbContext _db;
    private readonly INotificationSender _notifications;
    private readonly ILogger<FollowUpScheduler> _log;

    public FollowUpScheduler(
        AppDbContext db,
        INotificationSender notifications,
        ILogger<FollowUpScheduler> log)
    {
        _db = db;
        _notifications = notifications;
        _log = log;
    }

    public int GetIntervalDays(ConditionLevel level) => level switch
    {
        ConditionLevel.Stable => 7,
        ConditionLevel.Medium => 3,
        ConditionLevel.Critical => 1,
        _ => 7
    };

    public async Task RescheduleAsync(int patientId, CancellationToken ct = default)
    {
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.PatientId == patientId, ct);
        if (patient == null) return;

        var anchor = patient.LastFollowUpAt ?? DateTime.UtcNow;
        patient.NextFollowUpAt = anchor.AddDays(GetIntervalDays(patient.ConditionLevel));

        await _db.SaveChangesAsync(ct);
    }

    public async Task<int> ProcessDueFollowUpsAsync(CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;

        var due = await _db.Patients
            .Include(p => p.User)
            .Where(p => p.NextFollowUpAt != null && p.NextFollowUpAt <= now)
            .ToListAsync(ct);

        foreach (var p in due)
        {
            await _notifications.SendAsync(
                p.UserId,
                NotificationType.FollowUp,
                "How are you feeling today?",
                "Please reply with Good, Not Good or Emergency so your doctor can follow up.",
                payloadJson: $"{{\"patientId\":{p.PatientId}}}",
                ct: ct);

            p.LastFollowUpAt = now;
            p.NextFollowUpAt = now.AddDays(GetIntervalDays(p.ConditionLevel));
        }

        if (due.Count > 0)
        {
            await _db.SaveChangesAsync(ct);
            _log.LogInformation("Sent {Count} follow-up notifications.", due.Count);
        }

        return due.Count;
    }
}
