using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class PharmacyOrder
{
    public int Id { get; set; }
    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;
    public int? DoctorId { get; set; }
    public Doctor? Doctor { get; set; }
    public int? PrescriptionId { get; set; }
    public Prescription? Prescription { get; set; }
    public PharmacyOrderStatus Status { get; set; } = PharmacyOrderStatus.Pending;
    public decimal TotalPrice { get; set; }
    public string Notes { get; set; } = string.Empty;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ICollection<PharmacyOrderItem> Items { get; set; } =
        new List<PharmacyOrderItem>();
}
