namespace SPFS.Domain.Entities;

public class BloodInventory
{
    public int Id { get; set; }
    public string BloodType { get; set; } = string.Empty;
    public int AvailableUnits { get; set; }
    public int ReservedUnits { get; set; }
    public int MinimumRequiredUnits { get; set; } = 5;
    public DateTime LastUpdatedAt { get; set; } = DateTime.UtcNow;

    public string? UpdatedByUserId { get; set; }
    public ApplicationUser? UpdatedByUser { get; set; }

    public ICollection<BloodInventoryLog> Logs { get; set; } = new List<BloodInventoryLog>();
}
