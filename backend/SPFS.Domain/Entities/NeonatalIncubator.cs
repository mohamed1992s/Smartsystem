using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class NeonatalIncubator
{
    public int Id { get; set; }
    public string IncubatorNumber { get; set; } = string.Empty;
    public string RoomNumber { get; set; } = string.Empty;
    public int Floor { get; set; }
    public NeonatalIncubatorType IncubatorType { get; set; } = NeonatalIncubatorType.Standard;
    public CriticalCareResourceStatus Status { get; set; } = CriticalCareResourceStatus.Available;
    public bool HasOxygenSupport { get; set; }
    public bool HasPhototherapy { get; set; }
    public bool HasVentilatorSupport { get; set; }
    public string? WeightRange { get; set; }
    public string? Notes { get; set; }

    public int? CurrentPatientId { get; set; }
    public Patient? CurrentPatient { get; set; }

    public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ICollection<IncubatorBooking> Bookings { get; set; } = new List<IncubatorBooking>();
}
