namespace SPFS.Domain.Entities;

public class PharmacyOrderItem
{
    public int Id { get; set; }
    public int PharmacyOrderId { get; set; }
    public PharmacyOrder PharmacyOrder { get; set; } = null!;
    public int MedicineId { get; set; }
    public Medicine Medicine { get; set; } = null!;
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal TotalPrice { get; set; }
}
