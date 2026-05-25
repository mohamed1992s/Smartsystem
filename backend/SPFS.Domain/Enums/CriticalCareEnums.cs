namespace SPFS.Domain.Enums;

public enum IcuType
{
    GeneralIcu = 1,
    CardiacIcu = 2,
    SurgicalIcu = 3,
    PediatricIcu = 4,
    IsolationIcu = 5
}

public enum CriticalCareResourceStatus
{
    Available = 1,
    Occupied = 2,
    Reserved = 3,
    Maintenance = 4
}

public enum NeonatalIncubatorType
{
    Standard = 1,
    Intensive = 2,
    Isolation = 3
}

public enum CriticalCareUrgency
{
    Normal = 1,
    Urgent = 2,
    Critical = 3
}

public enum CriticalCareBookingStatus
{
    Pending = 1,
    Approved = 2,
    Rejected = 3,
    Confirmed = 4,
    Completed = 5,
    Cancelled = 6
}
