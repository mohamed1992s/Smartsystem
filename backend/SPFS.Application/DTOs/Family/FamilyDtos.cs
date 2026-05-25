using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Family;

public class FamilyPatientViewDto
{
    public int PatientId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public string DoctorName { get; set; } = string.Empty;
    public string DoctorSpecialization { get; set; } = string.Empty;
    public string DoctorSpecialty { get; set; } = string.Empty;
    public string Diagnosis { get; set; } = string.Empty;
    public ConditionLevel ConditionLevel { get; set; }
    public DateTime? LastFollowUpAt { get; set; }
    public DateTime? NextFollowUpAt { get; set; }
    public bool HasActiveEmergency { get; set; }
}
