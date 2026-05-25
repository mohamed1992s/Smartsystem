using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Pharmacy;

public class MedicineDto
{
    public int Id { get; set; }
    public string NameEn { get; set; } = string.Empty;
    public string NameAr { get; set; } = string.Empty;
    public string DescriptionEn { get; set; } = string.Empty;
    public string DescriptionAr { get; set; } = string.Empty;
    public int CategoryId { get; set; }
    public string CategoryNameEn { get; set; } = string.Empty;
    public string CategoryNameAr { get; set; } = string.Empty;
    public string DosageForm { get; set; } = string.Empty;
    public string Strength { get; set; } = string.Empty;
    public string Manufacturer { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int StockQuantity { get; set; }
    public bool RequiresPrescription { get; set; }
    public bool IsActive { get; set; }
}

public class CreateMedicineRequest
{
    [Required, MaxLength(200)] public string NameEn { get; set; } = string.Empty;
    [MaxLength(200)] public string NameAr { get; set; } = string.Empty;
    [MaxLength(2000)] public string DescriptionEn { get; set; } = string.Empty;
    [MaxLength(2000)] public string DescriptionAr { get; set; } = string.Empty;
    [Required] public int CategoryId { get; set; }
    [Required, MaxLength(80)] public string DosageForm { get; set; } = string.Empty;
    [MaxLength(80)] public string Strength { get; set; } = string.Empty;
    [MaxLength(200)] public string Manufacturer { get; set; } = string.Empty;
    [Range(0, 1000000)] public decimal Price { get; set; }
    [Range(0, 1000000)] public int StockQuantity { get; set; }
    public bool RequiresPrescription { get; set; }
    public bool IsActive { get; set; } = true;
}

public class UpdateMedicineRequest : CreateMedicineRequest
{
}

public class UpdateMedicineStockRequest
{
    public int? StockQuantity { get; set; }
    public int? Quantity { get; set; }
    [MaxLength(500)] public string Reason { get; set; } = string.Empty;
}

public class MedicineCategoryDto
{
    public int Id { get; set; }
    public string NameEn { get; set; } = string.Empty;
    public string NameAr { get; set; } = string.Empty;
    public string DescriptionEn { get; set; } = string.Empty;
    public string DescriptionAr { get; set; } = string.Empty;
    public bool IsActive { get; set; }
}

public class CreateMedicineCategoryRequest
{
    [Required, MaxLength(150)] public string NameEn { get; set; } = string.Empty;
    [MaxLength(150)] public string NameAr { get; set; } = string.Empty;
    [MaxLength(1000)] public string DescriptionEn { get; set; } = string.Empty;
    [MaxLength(1000)] public string DescriptionAr { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;
}

public class UpdateMedicineCategoryRequest : CreateMedicineCategoryRequest
{
}

public class CreatePharmacyOrderRequest
{
    [Required] public int PatientId { get; set; }
    public int? PrescriptionId { get; set; }
    [MaxLength(2000)] public string? Notes { get; set; }

    [Required, MinLength(1)]
    public List<CreatePharmacyOrderItemRequest> Items { get; set; } = new();
}

public class CreatePharmacyOrderItemRequest
{
    [Required] public int MedicineId { get; set; }
    [Range(1, 1000)] public int Quantity { get; set; }
}

public class PharmacyOrderDto
{
    public int Id { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int? DoctorId { get; set; }
    public string DoctorName { get; set; } = string.Empty;
    public string DoctorSpecialization { get; set; } = string.Empty;
    public string DoctorSpecialty { get; set; } = string.Empty;
    public int? PrescriptionId { get; set; }
    public PharmacyOrderStatus Status { get; set; }
    public decimal TotalPrice { get; set; }
    public string Notes { get; set; } = string.Empty;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
    public List<PharmacyOrderItemDto> Items { get; set; } = new();
}

public class PharmacyOrderItemDto
{
    public int MedicineId { get; set; }
    public string MedicineNameEn { get; set; } = string.Empty;
    public string MedicineNameAr { get; set; } = string.Empty;
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public decimal TotalPrice { get; set; }
}

public class UpdatePharmacyOrderStatusRequest
{
    [Required] public PharmacyOrderStatus Status { get; set; }
    [MaxLength(1000)] public string? RejectionReason { get; set; }
}
