using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// A scheduled appointment created by a Doctor for one of their Patients.
/// </summary>
public class Appointment
{
    public int AppointmentId { get; set; }

    public int DoctorId { get; set; }
    public Doctor Doctor { get; set; } = null!;

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    /// <summary>UTC date and time of the appointment.</summary>
    public DateTime ScheduledAt { get; set; }

    public string Notes { get; set; } = string.Empty;

    public AppointmentStatus Status { get; set; } = AppointmentStatus.Scheduled;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
