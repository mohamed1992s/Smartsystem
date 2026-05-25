namespace SPFS.Domain.Entities;

/// <summary>
/// Audit record for every emergency event raised for a patient.
/// Used by the Hospital Dashboard.
/// </summary>
public class EmergencyAlert
{
    public int EmergencyAlertId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    /// <summary>Human-readable reason ("Patient reported Emergency", "Doctor escalation"…).</summary>
    public string Reason { get; set; } = string.Empty;

    public DateTime RaisedAt { get; set; } = DateTime.UtcNow;
    public bool Acknowledged { get; set; }
    public DateTime? AcknowledgedAt { get; set; }
    public string? AcknowledgedByUserId { get; set; }
}
