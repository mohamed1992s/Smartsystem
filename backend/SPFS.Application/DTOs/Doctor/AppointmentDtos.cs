using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Doctor;

/// <summary>
/// Command (CQRS-style) used by a Doctor to create an appointment for a Patient.
/// </summary>
public class CreateAppointmentCommand
{
    [Required] public int PatientId { get; set; }

    [Required] public DateTime ScheduledAt { get; set; }

    [MaxLength(2000)] public string Notes { get; set; } = string.Empty;
}

public class AppointmentDto
{
    public int AppointmentId { get; set; }
    public int DoctorId { get; set; }
    public string DoctorName { get; set; } = string.Empty;
    public string DoctorSpecialization { get; set; } = string.Empty;
    public string DoctorSpecialty { get; set; } = string.Empty;
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public DateTime ScheduledAt { get; set; }
    public string Notes { get; set; } = string.Empty;
    public AppointmentStatus Status { get; set; }
}
