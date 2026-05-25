using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

/// <summary>
/// Mock notification sender. Persists every outbound notification in the
/// database (so clients can poll/list them in-app) and writes a structured
/// log line. Replace with FCM/SMS in production.
/// </summary>
public class NotificationSender : INotificationSender
{
    private readonly AppDbContext _db;
    private readonly ILogger<NotificationSender> _log;

    public NotificationSender(AppDbContext db, ILogger<NotificationSender> log)
    {
        _db = db;
        _log = log;
    }

    public async Task<Notification> SendAsync(
        string recipientUserId,
        NotificationType type,
        string title,
        string body,
        string? payloadJson = null,
        NotificationChannel channel = NotificationChannel.InApp,
        CancellationToken ct = default)
    {
        var userExists = await _db.Users.AnyAsync(u => u.Id == recipientUserId, ct);
        if (!userExists)
            throw new NotFoundException($"Recipient user '{recipientUserId}' not found.");

        var notification = new Notification
        {
            RecipientUserId = recipientUserId,
            Type = type,
            Channel = channel,
            Title = title,
            Body = body,
            PayloadJson = payloadJson,
            CreatedAt = DateTime.UtcNow
        };

        _db.Notifications.Add(notification);
        await _db.SaveChangesAsync(ct);

        _log.LogInformation(
            "[Notify:{Channel}] {Type} → user {UserId} :: {Title} | {Body}",
            channel, type, recipientUserId, title, body);

        return notification;
    }
}
