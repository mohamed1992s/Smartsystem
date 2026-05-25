using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.FollowUpModule;

/// <summary>
/// What the patient app shows in the QR image. The QR image's payload is
/// the <see cref="QrPayload"/> string. Doctors scan it and POST it to
/// <c>/api/patientsqr/scan</c>.
/// </summary>
public class PatientQrDto
{
    public int PatientId { get; set; }
    public string QrPayload { get; set; } = string.Empty; // spfs://patient?pid=...&t=...
    public DateTime IssuedAt { get; set; }
    public DateTime? ExpiresAt { get; set; }
}

public class ScanQrCommand
{
    /// <summary>Raw payload as decoded from the QR image (the spfs:// URI).</summary>
    public string QrPayload { get; set; } = string.Empty;
}

public class ScannedPatientDto
{
    public int PatientId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public Gender Gender { get; set; }
    public DateTime DateOfBirth { get; set; }
    public string PhoneNumber { get; set; } = string.Empty;
    public string Diagnosis { get; set; } = string.Empty;
    public ConditionLevel ConditionLevel { get; set; }
    public RiskLevel? LatestRiskLevel { get; set; }
    public DateTime? LastCheckInAt { get; set; }
    public int OpenAlerts { get; set; }
    public bool HasActivePlan { get; set; }
}
