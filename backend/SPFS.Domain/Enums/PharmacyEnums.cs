namespace SPFS.Domain.Enums;

public enum PharmacyOrderStatus
{
    Pending = 1,
    Approved = 2,
    Rejected = 3,
    Preparing = 4,
    ReadyForPickup = 5,
    Completed = 6,
    Cancelled = 7
}

public enum MedicineStockChangeType
{
    AddStock = 1,
    RemoveStock = 2,
    OrderReserved = 3,
    OrderCompleted = 4,
    OrderCancelled = 5,
    ManualAdjustment = 6
}
