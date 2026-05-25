using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// A persisted notification record. Real delivery is performed by an
/// <c>INotificationSender</c> infrastructure service (mocked here as a logger),
/// but every outbound message is also stored in this table so it can be
/// surfaced in-app and audited.
/// </summary>
public class Notification
{
    public long NotificationId { get; set; }

    /// <summary>The Identity user this notification was delivered to.</summary>
    public string RecipientUserId { get; set; } = string.Empty;
    public ApplicationUser Recipient { get; set; } = null!;

    public NotificationType Type { get; set; }
    public NotificationChannel Channel { get; set; } = NotificationChannel.InApp;

    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;

    /// <summary>Optional JSON payload used by clients (medicine name, doseId, …).</summary>
    public string? PayloadJson { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ReadAt { get; set; }
    public bool IsRead => ReadAt.HasValue;
}
