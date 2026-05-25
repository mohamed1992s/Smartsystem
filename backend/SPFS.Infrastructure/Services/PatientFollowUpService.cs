using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class PatientFollowUpService : IPatientFollowUpService
{
    private static readonly int[] RemovedNotificationTypeValues = { 5, 6, 7 };

    /// <summary>
    /// Window used to count "recent" NotGood responses for the multiple-NotGood
    /// auto-escalation rule.
    /// </summary>
    private static readonly TimeSpan NotGoodWindow = TimeSpan.FromDays(7);

    /// <summary>How many NotGoods (within <see cref="NotGoodWindow"/>, with no
    /// intervening Good) trigger an automatic emergency.</summary>
    private const int NotGoodThreshold = 3;

    private readonly AppDbContext _db;
    private readonly IEmergencyService _emergency;

    public PatientFollowUpService(AppDbContext db, IEmergencyService emergency)
    {
        _db = db;
        _emergency = emergency;
    }

    public async Task SubmitResponseAsync(string patientUserId, SubmitPatientResponseCommand command)
    {
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        await PersistAndEscalateAsync(patient.PatientId, command);
    }

    public async Task SubmitResponseForPatientAsync(int patientId, SubmitPatientResponseCommand command)
    {
        var exists = await _db.Patients.AnyAsync(p => p.PatientId == patientId);
        if (!exists)
            throw new NotFoundException($"Patient #{patientId} not found.");

        await PersistAndEscalateAsync(patientId, command);
    }

    /// <summary>
    /// Stores the response and applies the alert-escalation rules:
    ///   • Emergency  → always raises an alert.
    ///   • NotGood    → only raises an alert when ≥ <see cref="NotGoodThreshold"/>
    ///                  NotGoods occurred in the last <see cref="NotGoodWindow"/>
    ///                  with no intervening Good.
    ///   • Good       → no escalation.
    /// </summary>
    private async Task PersistAndEscalateAsync(int patientId, SubmitPatientResponseCommand command)
    {
        var response = new PatientResponse
        {
            PatientId = patientId,
            Status = command.Status,
            Comment = command.Comment,
            FollowUpNotificationId = command.FollowUpNotificationId,
            SubmittedAt = DateTime.UtcNow
        };

        _db.PatientResponses.Add(response);
        await _db.SaveChangesAsync();

        var shouldEscalate = false;
        string? reason = null;

        if (command.Status == PatientResponseStatus.Emergency)
        {
            shouldEscalate = true;
            reason = "Patient reported an emergency.";
        }
        else if (command.Status == PatientResponseStatus.NotGood)
        {
            // Look at the recent run of responses (newest first).
            var since = DateTime.UtcNow - NotGoodWindow;
            var recent = await _db.PatientResponses
                .AsNoTracking()
                .Where(r => r.PatientId == patientId && r.SubmittedAt >= since)
                .OrderByDescending(r => r.SubmittedAt)
                .Select(r => r.Status)
                .ToListAsync();

            // Count consecutive NotGoods from newest until we hit a Good.
            var consecutiveNotGood = 0;
            foreach (var status in recent)
            {
                if (status == PatientResponseStatus.Good) break;
                if (status == PatientResponseStatus.NotGood) consecutiveNotGood++;
                // Emergency rows don't count but also don't break the chain.
            }

            if (consecutiveNotGood >= NotGoodThreshold)
            {
                shouldEscalate = true;
                reason = $"Patient reported NotGood {consecutiveNotGood} time(s) " +
                         $"within the last {NotGoodWindow.Days} days.";
            }
        }

        if (shouldEscalate && reason is not null)
            await _emergency.RaiseAsync(patientId, reason);

        response.Processed = true;
        await _db.SaveChangesAsync();
    }

    public async Task<IReadOnlyList<NotificationDto>> GetMyNotificationsAsync(string userId, int take = 50)
    {
        if (take <= 0 || take > 200) take = 50;

        return await _db.Notifications
            .AsNoTracking()
            .Where(n => n.RecipientUserId == userId)
            .Where(n => !RemovedNotificationTypeValues.Contains((int)n.Type))
            .OrderByDescending(n => n.CreatedAt)
            .Take(take)
            .Select(n => new NotificationDto
            {
                NotificationId = n.NotificationId,
                Type = n.Type,
                Title = n.Title,
                Body = n.Body,
                PayloadJson = n.PayloadJson,
                CreatedAt = n.CreatedAt,
                ReadAt = n.ReadAt,
                IsRead = n.ReadAt != null
            })
            .ToListAsync();
    }

    public async Task MarkNotificationReadAsync(string userId, long notificationId)
    {
        var n = await _db.Notifications
            .FirstOrDefaultAsync(x => x.NotificationId == notificationId && x.RecipientUserId == userId)
            ?? throw new NotFoundException("Notification not found.");

        if (n.ReadAt == null)
        {
            n.ReadAt = DateTime.UtcNow;
            await _db.SaveChangesAsync();
        }
    }

    public async Task MarkAllNotificationsReadAsync(string userId)
    {
        var now = DateTime.UtcNow;
        await _db.Notifications
            .Where(x => x.RecipientUserId == userId && x.ReadAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(n => n.ReadAt, now));
    }
}
