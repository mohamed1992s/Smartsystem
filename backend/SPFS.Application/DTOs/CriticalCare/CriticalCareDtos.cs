using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.CriticalCare;

public class IcuRoomDto
{
    public int Id { get; set; }
    public string RoomNumber { get; set; } = string.Empty;
    public int Floor { get; set; }
    public string? BedNumber { get; set; }
    public string IcuType { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public bool HasVentilator { get; set; }
    public bool HasMonitor { get; set; }
    public bool HasOxygen { get; set; }
    public string? Notes { get; set; }
    public int? CurrentPatientId { get; set; }
    public string? CurrentPatientName { get; set; }
    public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
}

public class CreateIcuRoomRequest
{
    [Required, MaxLength(50)] public string RoomNumber { get; set; } = string.Empty;
    [Range(0, 200)] public int Floor { get; set; }
    [MaxLength(50)] public string? BedNumber { get; set; }
    [Required] public IcuType IcuType { get; set; } = IcuType.GeneralIcu;
    public bool HasVentilator { get; set; }
    public bool HasMonitor { get; set; }
    public bool HasOxygen { get; set; }
    [MaxLength(2000)] public string? Notes { get; set; }
    [Range(0, 1000000)] public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
}

public class UpdateIcuRoomRequest : CreateIcuRoomRequest
{
    [Required] public CriticalCareResourceStatus Status { get; set; } = CriticalCareResourceStatus.Available;
}

public class UpdateCriticalCareResourceStatusRequest
{
    [Required] public CriticalCareResourceStatus Status { get; set; }
}

public class CreateIcuBookingRequest
{
    [Required] public int IcuRoomId { get; set; }
    public int? PatientId { get; set; }
    [Required] public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    [Required, MaxLength(1000)] public string Reason { get; set; } = string.Empty;
    [Required] public CriticalCareUrgency Urgency { get; set; } = CriticalCareUrgency.Normal;
}

public class UpdateIcuBookingStatusRequest
{
    [Required] public CriticalCareBookingStatus Status { get; set; }
    [MaxLength(1000)] public string? RejectionReason { get; set; }
}

public class IcuBookingDto
{
    public int Id { get; set; }
    public int IcuRoomId { get; set; }
    public string IcuRoomNumber { get; set; } = string.Empty;
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int? DoctorId { get; set; }
    public string? DoctorName { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string Reason { get; set; } = string.Empty;
    public string Urgency { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class NeonatalIncubatorDto
{
    public int Id { get; set; }
    public string IncubatorNumber { get; set; } = string.Empty;
    public string RoomNumber { get; set; } = string.Empty;
    public int Floor { get; set; }
    public string IncubatorType { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public bool HasOxygenSupport { get; set; }
    public bool HasPhototherapy { get; set; }
    public bool HasVentilatorSupport { get; set; }
    public string? WeightRange { get; set; }
    public string? Notes { get; set; }
    public int? CurrentPatientId { get; set; }
    public string? CurrentPatientName { get; set; }
    public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
}

public class CreateIncubatorRequest
{
    [Required, MaxLength(50)] public string IncubatorNumber { get; set; } = string.Empty;
    [Required, MaxLength(50)] public string RoomNumber { get; set; } = string.Empty;
    [Range(0, 200)] public int Floor { get; set; }
    [Required] public NeonatalIncubatorType IncubatorType { get; set; } = NeonatalIncubatorType.Standard;
    public bool HasOxygenSupport { get; set; }
    public bool HasPhototherapy { get; set; }
    public bool HasVentilatorSupport { get; set; }
    [MaxLength(100)] public string? WeightRange { get; set; }
    [MaxLength(2000)] public string? Notes { get; set; }
    [Range(0, 1000000)] public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
}

public class UpdateIncubatorRequest : CreateIncubatorRequest
{
    [Required] public CriticalCareResourceStatus Status { get; set; } = CriticalCareResourceStatus.Available;
}

public class CreateIncubatorBookingRequest
{
    [Required] public int IncubatorId { get; set; }
    public int? PatientId { get; set; }
    [MaxLength(200)] public string? BabyName { get; set; }
    [Range(0, 3650)] public int? BabyAgeDays { get; set; }
    [Range(0, 100)] public decimal? BabyWeight { get; set; }
    [Required] public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    [Required, MaxLength(1000)] public string Reason { get; set; } = string.Empty;
    [Required] public CriticalCareUrgency Urgency { get; set; } = CriticalCareUrgency.Normal;
}

public class UpdateIncubatorBookingStatusRequest
{
    [Required] public CriticalCareBookingStatus Status { get; set; }
    [MaxLength(1000)] public string? RejectionReason { get; set; }
}

public class IncubatorBookingDto
{
    public int Id { get; set; }
    public int IncubatorId { get; set; }
    public string IncubatorNumber { get; set; } = string.Empty;
    public string IncubatorRoomNumber { get; set; } = string.Empty;
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int? DoctorId { get; set; }
    public string? DoctorName { get; set; }
    public string? BabyName { get; set; }
    public int? BabyAgeDays { get; set; }
    public decimal? BabyWeight { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string Reason { get; set; } = string.Empty;
    public string Urgency { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; }
}
