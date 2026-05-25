using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class IcuRoom
{
    public int Id { get; set; }
    public string RoomNumber { get; set; } = string.Empty;
    public int Floor { get; set; }
    public string? BedNumber { get; set; }
    public IcuType IcuType { get; set; } = IcuType.GeneralIcu;
    public CriticalCareResourceStatus Status { get; set; } = CriticalCareResourceStatus.Available;
    public bool HasVentilator { get; set; }
    public bool HasMonitor { get; set; }
    public bool HasOxygen { get; set; }
    public string? Notes { get; set; }

    public int? CurrentPatientId { get; set; }
    public Patient? CurrentPatient { get; set; }

    public decimal? PricePerDay { get; set; }
    public DateTime? LastCleanedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ICollection<IcuBooking> Bookings { get; set; } = new List<IcuBooking>();
}
