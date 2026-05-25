using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Emergency;

public class TriggerEmergencyCommand
{
    public EmergencyTriageLevel TriageLevel { get; set; } = EmergencyTriageLevel.Red;

    [MaxLength(500)]
    public string? Reason { get; set; }
}

public class ResolveEmergencyCommand
{
    [MaxLength(2000)]
    public string? Notes { get; set; }
}

public class EmergencyDto
{
    public Guid EmergencyId { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public EmergencyTriageLevel TriageLevel { get; set; }
    public EmergencyStatus Status { get; set; }
    public string Reason { get; set; } = string.Empty;
    public DateTime TriggeredAt { get; set; }
    public DateTime? RespondingAt { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public int? AssignedDoctorId { get; set; }
    public string? AssignedDoctorName { get; set; }
}

public class EmergencyLogDto
{
    public long EmergencyLogId { get; set; }
    public Guid EmergencyId { get; set; }
    public EmergencyLogAction Action { get; set; }
    public EmergencyStatus? FromStatus { get; set; }
    public EmergencyStatus? ToStatus { get; set; }
    public string? ActorUserId { get; set; }
    public string? Note { get; set; }
    public DateTime CreatedAt { get; set; }
}
