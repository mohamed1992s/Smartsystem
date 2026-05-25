using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class BloodRequest
{
    public int Id { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int? DoctorId { get; set; }
    public Doctor? Doctor { get; set; }

    public string RequestedBloodType { get; set; } = string.Empty;
    public int UnitsRequested { get; set; }
    public string Reason { get; set; } = string.Empty;
    public BloodRequestUrgency Urgency { get; set; } = BloodRequestUrgency.Normal;
    public BloodRequestStatus Status { get; set; } = BloodRequestStatus.Pending;
    public string? RejectionReason { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public string? ReviewedByUserId { get; set; }
    public ApplicationUser? ReviewedByUser { get; set; }

    public DateTime? FulfilledAt { get; set; }
}
