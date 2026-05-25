using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.BackgroundServices;

/// <summary>
/// Periodically scans <c>MedicationDose</c> rows whose <c>ScheduledAt</c> is in
/// the past and have not yet had a reminder sent. For each one it emits a
/// notification via <see cref="INotificationSender"/> (medicine name, dosage,
/// reminder message) and flips <c>ReminderSent</c>.
/// </summary>
public class MedicationReminderWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<MedicationReminderWorker> _log;

    /// <summary>How often the worker wakes up. 1 minute is enough for minute-precision dosing.</summary>
    private static readonly TimeSpan TickInterval = TimeSpan.FromMinutes(1);

    /// <summary>Don't bother sending reminders that are already this stale.</summary>
    private static readonly TimeSpan MaxLateness = TimeSpan.FromHours(2);

    public MedicationReminderWorker(IServiceScopeFactory scopes, ILogger<MedicationReminderWorker> log)
    {
        _scopes = scopes;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _log.LogInformation("MedicationReminderWorker started.");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await TickAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _log.LogError(ex, "MedicationReminderWorker tick failed.");
            }

            try { await Task.Delay(TickInterval, stoppingToken); }
            catch (TaskCanceledException) { /* shutting down */ }
        }
    }

    private async Task TickAsync(CancellationToken ct)
    {
        using var scope = _scopes.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var notifier = scope.ServiceProvider.GetRequiredService<INotificationSender>();

        var now = DateTime.UtcNow;
        var floor = now - MaxLateness;

        var dueDoses = await db.MedicationDoses
            .Include(d => d.MedicationSchedule)
            .Include(d => d.Patient)
            .Where(d => !d.ReminderSent && d.ScheduledAt <= now && d.ScheduledAt >= floor)
            .OrderBy(d => d.ScheduledAt)
            .Take(200)
            .ToListAsync(ct);

        foreach (var dose in dueDoses)
        {
            var medicine = dose.MedicationSchedule.MedicineName;
            var dosage = dose.MedicationSchedule.DosageAmount;

            await notifier.SendAsync(
                dose.Patient.UserId,
                NotificationType.MedicationReminder,
                $"💊 Time for {medicine}",
                $"Please take your {medicine} ({dosage}) now.",
                payloadJson:
                    $"{{\"medicationDoseId\":{dose.MedicationDoseId}," +
                    $"\"scheduleId\":{dose.MedicationScheduleId}," +
                    $"\"medicine\":\"{medicine}\"}}",
                ct: ct);

            dose.ReminderSent = true;
            dose.ReminderSentAt = now;
        }

        if (dueDoses.Count > 0)
        {
            await db.SaveChangesAsync(ct);
            _log.LogInformation("Dispatched {Count} medication reminders.", dueDoses.Count);
        }
    }
}
