using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Patient;

/// <summary>Patient replies to a follow-up: Good / NotGood / Emergency.</summary>
public class SubmitPatientResponseCommand
{
    [Required] public PatientResponseStatus Status { get; set; }

    [MaxLength(2000)] public string? Comment { get; set; }

    /// <summary>Optional id of the follow-up notification this response answers.</summary>
    public long? FollowUpNotificationId { get; set; }
}

public class NotificationDto
{
    public long NotificationId { get; set; }
    public NotificationType Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;
    public string? PayloadJson { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? ReadAt { get; set; }
    public bool IsRead { get; set; }
}
