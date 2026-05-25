using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class IncubatorBooking
{
    public int Id { get; set; }

    public int IncubatorId { get; set; }
    public NeonatalIncubator Incubator { get; set; } = null!;

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int? DoctorId { get; set; }
    public Doctor? Doctor { get; set; }

    public string RequestedByUserId { get; set; } = string.Empty;
    public ApplicationUser RequestedByUser { get; set; } = null!;

    public string? BabyName { get; set; }
    public int? BabyAgeDays { get; set; }
    public decimal? BabyWeight { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string Reason { get; set; } = string.Empty;
    public CriticalCareUrgency Urgency { get; set; } = CriticalCareUrgency.Normal;
    public CriticalCareBookingStatus Status { get; set; } = CriticalCareBookingStatus.Pending;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
