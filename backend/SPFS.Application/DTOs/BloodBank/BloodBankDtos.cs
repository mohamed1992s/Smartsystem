using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.BloodBank;

public class BloodInventoryDto
{
    public int Id { get; set; }
    public string BloodType { get; set; } = string.Empty;
    public int AvailableUnits { get; set; }
    public int ReservedUnits { get; set; }
    public int MinimumRequiredUnits { get; set; }
    public bool IsLowStock { get; set; }
    public DateTime LastUpdatedAt { get; set; }
}

public class BloodDonationDto
{
    public int Id { get; set; }
    public string DonorName { get; set; } = string.Empty;
    public string? DonorPhone { get; set; }
    public string DonorBloodType { get; set; } = string.Empty;
    public int UnitsDonated { get; set; }
    public DateTime DonationDate { get; set; }
    public string? Notes { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateBloodDonationRequest
{
    [Required, MaxLength(200)] public string DonorName { get; set; } = string.Empty;
    [MaxLength(30)] public string? DonorPhone { get; set; }
    [Required, MaxLength(3)] public string DonorBloodType { get; set; } = string.Empty;
    [Range(1, 100)] public int UnitsDonated { get; set; }
    [Required] public DateTime DonationDate { get; set; }
    [MaxLength(1000)] public string? Notes { get; set; }
}

public class CreateBloodRequestRequest
{
    public int? PatientId { get; set; }
    [Required, MaxLength(3)] public string RequestedBloodType { get; set; } = string.Empty;
    [Range(1, 100)] public int UnitsRequested { get; set; }
    [Required, MaxLength(1000)] public string Reason { get; set; } = string.Empty;
    [Required] public BloodRequestUrgency Urgency { get; set; } = BloodRequestUrgency.Normal;
}

public class UpdateBloodRequestStatusRequest
{
    [Required] public BloodRequestStatus Status { get; set; }
    [MaxLength(1000)] public string? RejectionReason { get; set; }
}

public class AdjustBloodInventoryRequest
{
    [Required, MaxLength(3)] public string BloodType { get; set; } = string.Empty;
    public int UnitsChange { get; set; }
    [MaxLength(1000)] public string? Reason { get; set; }
}

public class BloodRequestDto
{
    public int Id { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int? DoctorId { get; set; }
    public string? DoctorName { get; set; }
    public string RequestedBloodType { get; set; } = string.Empty;
    public int UnitsRequested { get; set; }
    public string Reason { get; set; } = string.Empty;
    public string Urgency { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
    public DateTime? FulfilledAt { get; set; }
}
