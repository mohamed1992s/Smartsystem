namespace SPFS.Domain.Entities;

public class Medicine
{
    public int Id { get; set; }
    public string NameEn { get; set; } = string.Empty;
    public string NameAr { get; set; } = string.Empty;
    public string DescriptionEn { get; set; } = string.Empty;
    public string DescriptionAr { get; set; } = string.Empty;
    public int CategoryId { get; set; }
    public MedicineCategory Category { get; set; } = null!;
    public string DosageForm { get; set; } = string.Empty;
    public string Strength { get; set; } = string.Empty;
    public string Manufacturer { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int StockQuantity { get; set; }
    public bool RequiresPrescription { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ICollection<PharmacyOrderItem> PharmacyOrderItems { get; set; } =
        new List<PharmacyOrderItem>();

    public ICollection<MedicineStockLog> StockLogs { get; set; } =
        new List<MedicineStockLog>();
}
