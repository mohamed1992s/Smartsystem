namespace SPFS.Domain.Enums;

/// <summary>
/// Diagnosis / condition level assigned by the doctor. Drives the
/// automatic follow-up cadence (Stable=7d, Medium=3d, Critical=1d).
/// </summary>
public enum ConditionLevel
{
    Stable = 1,
    Medium = 2,
    Critical = 3
}

/// <summary>
/// Status the patient sends back when answering a follow-up.
/// </summary>
public enum PatientResponseStatus
{
    Good = 1,
    NotGood = 2,
    Emergency = 3
}

/// <summary>
/// Channel hint used by the notification dispatcher.
/// In production this could map to FCM / SMS / Email.
/// </summary>
public enum NotificationChannel
{
    InApp = 1,
    Push = 2,
    Sms = 3,
    Email = 4
}

public enum NotificationType
{
    MedicationReminder = 1,
    FollowUp = 2,
    EmergencyAlert = 3,
    AppointmentReminder = 4,
    General = 99
}

public enum AppointmentStatus
{
    Scheduled = 1,
    Completed = 2,
    Cancelled = 3,
    NoShow = 4
}
