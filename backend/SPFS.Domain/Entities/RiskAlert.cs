using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// An automatic alert raised by the system when scoring rules trigger
/// (high risk score, emergency keyword, missed follow-up, missed
/// medication, repeated NotGood). One row per detection. Doctors
/// acknowledge/resolve them from the dashboard.
/// </summary>
public class RiskAlert
{
    public long RiskAlertId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int? DoctorId { get; set; }
    public Doctor? Doctor { get; set; }

    public AlertType Type { get; set; }
    public AlertSeverity Severity { get; set; } = AlertSeverity.Warning;
    public RiskLevel RiskLevel { get; set; } = RiskLevel.Moderate;

    public string Message { get; set; } = string.Empty;

    /// <summary>Optional pointer to the response that produced the alert.</summary>
    public long? FollowUpResponseId { get; set; }

    public DateTime RaisedAt { get; set; } = DateTime.UtcNow;

    public bool Acknowledged { get; set; }
    public DateTime? AcknowledgedAt { get; set; }
    public string? AcknowledgedByUserId { get; set; }

    public bool Resolved { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public string? ResolutionNotes { get; set; }
}
