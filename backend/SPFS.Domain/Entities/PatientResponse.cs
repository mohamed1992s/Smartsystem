using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// A reply submitted by a patient in response to a follow-up notification
/// ("How are you feeling today?"). When <see cref="Status"/> is
/// <see cref="PatientResponseStatus.Emergency"/> the system triggers the
/// emergency alert workflow (notify hospital + family, mark Critical).
/// </summary>
public class PatientResponse
{
    public int PatientResponseId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    /// <summary>Optional follow-up notification this response is answering.</summary>
    public long? FollowUpNotificationId { get; set; }
    public Notification? FollowUpNotification { get; set; }

    public PatientResponseStatus Status { get; set; }
    public string? Comment { get; set; }

    public DateTime SubmittedAt { get; set; } = DateTime.UtcNow;

    /// <summary>True once the system has reacted (e.g. raised an alert).</summary>
    public bool Processed { get; set; }
}
