namespace SPFS.Application.DTOs.Notifications;

public class InAppNotificationDto
{
    public long Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string? RelatedEntityId { get; set; }
    public bool IsRead { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class InAppNotificationListResponse
{
    public IReadOnlyList<InAppNotificationDto> Notifications { get; set; } =
        Array.Empty<InAppNotificationDto>();
}
