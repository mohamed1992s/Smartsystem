using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// Real-time SOS incident raised by a patient and handled by medical staff.
/// </summary>
public class Emergency
{
    public Guid EmergencyId { get; set; } = Guid.NewGuid();

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public EmergencyTriageLevel TriageLevel { get; set; } = EmergencyTriageLevel.Red;
    public EmergencyStatus Status { get; set; } = EmergencyStatus.Pending;

    public string Reason { get; set; } = string.Empty;

    public DateTime TriggeredAt { get; set; } = DateTime.UtcNow;
    public DateTime? RespondingAt { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public int? AssignedDoctorId { get; set; }
    public Doctor? AssignedDoctor { get; set; }

    public string? TriggeredByUserId { get; set; }
    public string? AcknowledgedByUserId { get; set; }
    public string? ResolvedByUserId { get; set; }
    public string? ResolutionNotes { get; set; }

    public ICollection<EmergencyLog> Logs { get; set; } = new List<EmergencyLog>();
}
