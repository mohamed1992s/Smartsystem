using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Domain.Enums;

namespace SPFS.Application.Interfaces;

// ─────────────────────── Follow-up plan service ───────────────────────

public interface IFollowUpPlanService
{
    Task<FollowUpPlanDto> CreatePlanAsync(string doctorUserId, CreateFollowUpPlanCommand cmd, CancellationToken ct = default);
    Task<FollowUpPlanDto> UpdatePlanAsync(string doctorUserId, int planId, UpdateFollowUpPlanCommand cmd, CancellationToken ct = default);
    Task PausePlanAsync(string doctorUserId, int planId, CancellationToken ct = default);
    Task ResumePlanAsync(string doctorUserId, int planId, CancellationToken ct = default);
    Task EndPlanAsync(string doctorUserId, int planId, CancellationToken ct = default);
    Task<FollowUpPlanDto?> GetActivePlanForPatientAsync(int patientId, CancellationToken ct = default);
    Task<IReadOnlyList<FollowUpPlanDto>> GetPlansForDoctorAsync(string doctorUserId, CancellationToken ct = default);

    /// <summary>Patient (or family) submits a structured response.</summary>
    Task<FollowUpResponseDto> SubmitResponseAsync(int patientId, SubmitFollowUpResponseCommand cmd, bool submittedByFamily, CancellationToken ct = default);

    Task<IReadOnlyList<FollowUpResponseDto>> GetResponseHistoryAsync(int patientId, int take = 50, CancellationToken ct = default);

    /// <summary>Worker hook – emit prompts whose <c>NextPromptAt</c> is due.</summary>
    Task<int> ProcessDuePromptsAsync(CancellationToken ct = default);
}

// ─────────────────────── Risk scoring engine ───────────────────────

public interface IRiskScoringService
{
    /// <summary>
    /// Apply rule-based scoring to a draft response and its yes/no answers.
    /// Mutates <c>RiskScore</c>, <c>RiskLevel</c>, and each answer's <c>Points</c>.
    /// Returns the totals.
    /// </summary>
    (int Score, RiskLevel Level) Score(SubmitFollowUpResponseCommand cmd, IReadOnlyDictionary<int, string> questionCodesById);
}

// ─────────────────────── Risk alerts ───────────────────────

public interface IRiskAlertService
{
    Task<RiskAlertDto> RaiseAsync(
        int patientId,
        AlertType type,
        AlertSeverity severity,
        RiskLevel riskLevel,
        string message,
        long? followUpResponseId = null,
        CancellationToken ct = default);

    Task<IReadOnlyList<RiskAlertDto>> GetForDoctorAsync(string doctorUserId, bool onlyOpen = true, CancellationToken ct = default);
    Task<IReadOnlyList<RiskAlertDto>> GetForPatientAsync(int patientId, CancellationToken ct = default);
    Task AcknowledgeAsync(string userId, long alertId, CancellationToken ct = default);
    Task ResolveAsync(string userId, long alertId, ResolveAlertCommand cmd, CancellationToken ct = default);

    Task<IReadOnlyList<DoctorDashboardPatientDto>> GetDashboardAsync(string doctorUserId, CancellationToken ct = default);
}

// ─────────────────────── Medication adherence ───────────────────────

public interface IMedicationLogService
{
    Task<MedicationLogDto> MarkAsync(int patientId, MarkMedicationCommand cmd, CancellationToken ct = default);
    Task<IReadOnlyList<MedicationLogDto>> GetTodayForPatientAsync(int patientId, CancellationToken ct = default);
    Task<IReadOnlyList<MedicationLogDto>> GetHistoryAsync(int patientId, int take = 100, CancellationToken ct = default);
    Task<MedicationAdherenceSummaryDto> GetSummaryAsync(int patientId, int days = 7, CancellationToken ct = default);

    /// <summary>Worker hook – sweep doses older than 1h still Pending → Missed and raise alerts.</summary>
    Task<int> ProcessMissedDosesAsync(CancellationToken ct = default);
}

// ─────────────────────── Patient QR ───────────────────────

public interface IPatientQrService
{
    /// <summary>Issue (or rotate) a QR token for the given patient.</summary>
    Task<PatientQrDto> IssueAsync(int patientId, CancellationToken ct = default);
    Task<PatientQrDto> GetCurrentAsync(int patientId, CancellationToken ct = default);
    Task RevokeAsync(int patientId, CancellationToken ct = default);

    /// <summary>Validate a scanned payload and return the patient summary.</summary>
    Task<ScannedPatientDto> ScanAsync(ScanQrCommand cmd, CancellationToken ct = default);
}

// ─────────────────────── Schedule sync (no Firebase) ───────────────────────

public interface IScheduleSyncService
{
    /// <summary>
    /// Returns upcoming follow-up prompts and medication doses (next N days)
    /// so the Flutter app can rebuild its local notification queue.
    /// </summary>
    Task<PatientScheduleSyncDto> GetForPatientAsync(int patientId, int days = 7, CancellationToken ct = default);
}
