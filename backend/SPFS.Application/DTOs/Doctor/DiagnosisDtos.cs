using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Doctor;

/// <summary>Doctor sets the patient's condition level (Stable / Medium / Critical).</summary>
public class SetConditionLevelCommand
{
    [Required] public int PatientId { get; set; }
    [Required] public ConditionLevel ConditionLevel { get; set; }

    /// <summary>Optional doctor notes saved to the follow-up record.</summary>
    [MaxLength(2000)] public string? Notes { get; set; }
}

public class DoctorPatientSummaryDto
{
    public int PatientId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public Gender Gender { get; set; }
    public DateTime DateOfBirth { get; set; }
    public DateTime DischargeDate { get; set; }
    public string Diagnosis { get; set; } = string.Empty;
    public ConditionLevel ConditionLevel { get; set; }
    public DateTime? NextFollowUpAt { get; set; }
    public DateTime? LastFollowUpAt { get; set; }
}

public class DoctorProfileDto
{
    public int DoctorId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public string Specialization { get; set; } = string.Empty;
    public string Specialty { get; set; } = string.Empty;
    public string? Avatar { get; set; }
    public string? AvatarUrl { get; set; }
}
