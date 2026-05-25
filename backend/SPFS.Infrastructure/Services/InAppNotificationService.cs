using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Notifications;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class InAppNotificationService : IInAppNotificationService
{
    private static readonly int[] RemovedNotificationTypeValues = { 5, 6, 7 };

    private readonly AppDbContext _db;

    public InAppNotificationService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<InAppNotificationListResponse> GetForUserAsync(
        string userId,
        bool unreadOnly,
        int take = 50,
        CancellationToken ct = default)
    {
        if (take <= 0 || take > 200) take = 50;

        var query = _db.Notifications
            .AsNoTracking()
            .Where(n => n.RecipientUserId == userId)
            .Where(n => !RemovedNotificationTypeValues.Contains((int)n.Type));

        if (unreadOnly)
            query = query.Where(n => n.ReadAt == null);

        var notifications = await query
            .OrderByDescending(n => n.CreatedAt)
            .Take(take)
            .ToListAsync(ct);

        return new InAppNotificationListResponse
        {
            Notifications = notifications.Select(Map).ToList()
        };
    }

    public async Task MarkReadAsync(string userId, long notificationId, CancellationToken ct = default)
    {
        var notification = await _db.Notifications
            .FirstOrDefaultAsync(n => n.NotificationId == notificationId && n.RecipientUserId == userId, ct)
            ?? throw new NotFoundException("Notification not found.");

        if (notification.ReadAt == null)
        {
            notification.ReadAt = DateTime.UtcNow;
            await _db.SaveChangesAsync(ct);
        }
    }

    public async Task MarkAllReadAsync(string userId, CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;
        await _db.Notifications
            .Where(n => n.RecipientUserId == userId && n.ReadAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(n => n.ReadAt, now), ct);
    }

    private static InAppNotificationDto Map(Notification notification) => new()
    {
        Id = notification.NotificationId,
        Title = notification.Title,
        Body = notification.Body,
        Type = notification.Type.ToString(),
        RelatedEntityId = ExtractRelatedEntityId(notification.PayloadJson),
        IsRead = notification.ReadAt.HasValue,
        CreatedAt = notification.CreatedAt
    };

    private static string? ExtractRelatedEntityId(string? payloadJson)
    {
        if (string.IsNullOrWhiteSpace(payloadJson))
            return null;

        try
        {
            using var doc = JsonDocument.Parse(payloadJson);
            foreach (var propertyName in new[]
                     {
                         "riskAlertId",
                         "appointmentId",
                         "notificationId",
                         "patientId"
                     })
            {
                if (!doc.RootElement.TryGetProperty(propertyName, out var value))
                    continue;

                return value.ValueKind switch
                {
                    JsonValueKind.Number => value.GetRawText(),
                    JsonValueKind.String => value.GetString(),
                    _ => value.GetRawText()
                };
            }
        }
        catch (JsonException)
        {
            return null;
        }

        return null;
    }
}
