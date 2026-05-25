namespace SPFS.Domain.Entities;

public class BloodDonation
{
    public int Id { get; set; }
    public string DonorName { get; set; } = string.Empty;
    public string? DonorPhone { get; set; }
    public string DonorBloodType { get; set; } = string.Empty;
    public int UnitsDonated { get; set; }
    public DateTime DonationDate { get; set; }
    public string? Notes { get; set; }

    public string? CreatedByUserId { get; set; }
    public ApplicationUser? CreatedByUser { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
