using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class BloodInventoryLog
{
    public int Id { get; set; }

    public int BloodInventoryId { get; set; }
    public BloodInventory BloodInventory { get; set; } = null!;

    public string BloodType { get; set; } = string.Empty;
    public BloodInventoryChangeType ChangeType { get; set; }
    public int UnitsChanged { get; set; }
    public int OldAvailableUnits { get; set; }
    public int NewAvailableUnits { get; set; }
    public string? Reason { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public string? CreatedByUserId { get; set; }
    public ApplicationUser? CreatedByUser { get; set; }
}
