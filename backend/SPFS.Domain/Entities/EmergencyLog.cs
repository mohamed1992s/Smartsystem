using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// Immutable audit row for every important emergency state transition.
/// </summary>
public class EmergencyLog
{
    public long EmergencyLogId { get; set; }

    public Guid EmergencyId { get; set; }
    public Emergency Emergency { get; set; } = null!;

    public EmergencyLogAction Action { get; set; }
    public EmergencyStatus? FromStatus { get; set; }
    public EmergencyStatus? ToStatus { get; set; }

    public string? ActorUserId { get; set; }
    public string? Note { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
