namespace SPFS.Domain.Enums;

public enum BloodRequestUrgency
{
    Normal = 1,
    Urgent = 2,
    Critical = 3
}

public enum BloodRequestStatus
{
    Pending = 1,
    Approved = 2,
    Rejected = 3,
    Fulfilled = 4,
    Cancelled = 5
}

public enum BloodInventoryChangeType
{
    DonationAdded = 1,
    ManualAdjustment = 2,
    RequestApproved = 3,
    RequestFulfilled = 4,
    RequestCancelled = 5
}
