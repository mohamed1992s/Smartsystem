using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.FollowUpModule;

public class RiskAlertDto
{
    public long RiskAlertId { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public AlertType Type { get; set; }
    public AlertSeverity Severity { get; set; }
    public RiskLevel RiskLevel { get; set; }
    public string Message { get; set; } = string.Empty;
    public DateTime RaisedAt { get; set; }
    public bool Acknowledged { get; set; }
    public DateTime? AcknowledgedAt { get; set; }
    public bool Resolved { get; set; }
    public DateTime? ResolvedAt { get; set; }
}

public class ResolveAlertCommand
{
    public string? Notes { get; set; }
}

/// <summary>
/// Doctor dashboard row. Sorted Critical → Moderate → Stable.
/// </summary>
public class DoctorDashboardPatientDto
{
    public int PatientId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public RiskLevel RiskLevel { get; set; }
    public ConditionLevel ConditionLevel { get; set; }
    public int OpenAlerts { get; set; }
    public DateTime? LastCheckInAt { get; set; }
    public PatientResponseStatus? LastStatus { get; set; }
    public DateTime? NextPromptAt { get; set; }
    public bool HasActivePlan { get; set; }
}
