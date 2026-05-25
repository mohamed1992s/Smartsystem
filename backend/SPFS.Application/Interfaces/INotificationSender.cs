using SPFS.Domain.Entities;
using SPFS.Domain.Enums;

namespace SPFS.Application.Interfaces;

/// <summary>
/// Low-level "delivery" abstraction. The concrete implementation in
/// Infrastructure can be swapped to FCM / SMS / Email; the in-app version
/// only persists the row and writes a log line.
/// </summary>
public interface INotificationSender
{
    /// <summary>
    /// Persists a Notification row for <paramref name="recipientUserId"/> and
    /// dispatches it through the configured channel(s). Returns the saved row.
    /// </summary>
    Task<Notification> SendAsync(
        string recipientUserId,
        NotificationType type,
        string title,
        string body,
        string? payloadJson = null,
        NotificationChannel channel = NotificationChannel.InApp,
        CancellationToken ct = default);
}
