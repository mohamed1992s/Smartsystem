using SPFS.Application.DTOs.Notifications;

namespace SPFS.Application.Interfaces;

public interface IInAppNotificationService
{
    Task<InAppNotificationListResponse> GetForUserAsync(
        string userId,
        bool unreadOnly,
        int take = 50,
        CancellationToken ct = default);

    Task MarkReadAsync(string userId, long notificationId, CancellationToken ct = default);
    Task MarkAllReadAsync(string userId, CancellationToken ct = default);
}
