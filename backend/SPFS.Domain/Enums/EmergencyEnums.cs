namespace SPFS.Domain.Enums;

public enum EmergencyTriageLevel
{
    Red = 1,
    Orange = 2,
    Yellow = 3
}

public enum EmergencyStatus
{
    Pending = 1,
    Responding = 2,
    Resolved = 3
}

public enum EmergencyLogAction
{
    Triggered = 1,
    Acknowledged = 2,
    Resolved = 3,
    StatusChanged = 4
}
