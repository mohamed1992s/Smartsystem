namespace SPFS.Domain.Enums;

/// <summary>
/// Risk level computed by the rule-based scoring engine from a patient's
/// answers to a follow-up check. Maps to the 3-tier color code on the
/// doctor dashboard (Stable=green, Moderate=yellow, Critical=red).
/// </summary>
public enum RiskLevel
{
    Stable = 1,
    Moderate = 2,
    Critical = 3
}

/// <summary>
/// Lifecycle of a doctor-authored follow-up plan.
/// </summary>
public enum FollowUpPlanStatus
{
    Active = 1,
    Paused = 2,
    Ended = 3,
    Completed = 4
}

/// <summary>
/// Severity of an automatic risk alert. Drives the color and the
/// notification channel mix (Critical also notifies Family).
/// </summary>
public enum AlertSeverity
{
    Info = 1,
    Warning = 2,
    Critical = 3
}

/// <summary>
/// What triggered an alert.
/// </summary>
public enum AlertType
{
    HighRiskScore = 1,        // computed risk == Critical
    EmergencyResponse = 2,    // patient/family pressed Emergency
    MissedFollowUp = 3,       // 2+ consecutive missed follow-ups
    MissedMedication = 4,     // 2+ missed doses in a day
    RepeatedNotGood = 5       // 3+ NotGood responses in 7 days
}

/// <summary>
/// State of a single medication dose for adherence tracking.
/// </summary>
public enum MedicationLogStatus
{
    Pending = 0,
    Taken = 1,
    Skipped = 2,
    Delayed = 3,
    Missed = 4
}

/// <summary>
/// Yes/No answer to a structured follow-up question.
/// </summary>
public enum YesNo
{
    No = 0,
    Yes = 1
}
