using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Patient;

/// <summary>
/// Patient self-service: book a new appointment with a chosen doctor.
/// Mirrors the spec section 📅 BOOK APPOINTMENTS.
/// </summary>
public class BookAppointmentCommand
{
    [Required] public int DoctorId { get; set; }
    [Required] public DateTime ScheduledAt { get; set; }
    [MaxLength(2000)] public string? Notes { get; set; }
}

/// <summary>Lightweight projection used by the patient when picking a doctor.</summary>
public class DoctorListItemDto
{
    public int DoctorId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Specialization { get; set; } = string.Empty;
    public string Specialty { get; set; } = string.Empty;
}

/// <summary>
/// Aggregated patient profile: identity + diagnosis + condition + assigned
/// doctor + follow-up cadence info. Backs the "📂 PATIENT PROFILE" view.
/// </summary>
public class PatientProfileDto
{
    public int PatientId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public string? Avatar { get; set; }
    public string? AvatarUrl { get; set; }
    public Gender Gender { get; set; }
    public DateTime DateOfBirth { get; set; }
    public DateTime DischargeDate { get; set; }
    public string Diagnosis { get; set; } = string.Empty;
    public ConditionLevel ConditionLevel { get; set; }

    public int DoctorId { get; set; }
    public string DoctorName { get; set; } = string.Empty;
    public string DoctorSpecialization { get; set; } = string.Empty;
    public string DoctorSpecialty { get; set; } = string.Empty;

    public DateTime? LastFollowUpAt { get; set; }
    public DateTime? NextFollowUpAt { get; set; }

    public bool HasActiveEmergency { get; set; }
}

/// <summary>One past patient health-status response (history view).</summary>
public class PatientResponseHistoryDto
{
    public int PatientResponseId { get; set; }
    public PatientResponseStatus Status { get; set; }
    public string? Comment { get; set; }
    public DateTime SubmittedAt { get; set; }
    public bool Processed { get; set; }
}

/// <summary>One upcoming/today medication dose, projected for the patient timeline.</summary>
public class MedicationScheduleItemDto
{
    public long MedicationDoseId { get; set; }
    public int MedicationScheduleId { get; set; }
    public int PrescriptionId { get; set; }
    public string MedicineName { get; set; } = string.Empty;
    public string DosageAmount { get; set; } = string.Empty;
    public DateTime ScheduledAt { get; set; }
    public bool ReminderSent { get; set; }
    public bool Taken { get; set; }
    public DateTime? TakenAt { get; set; }
}
