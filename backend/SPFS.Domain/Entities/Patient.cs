using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class Patient
{
    public int PatientId { get; set; }

    public string UserId { get; set; } = string.Empty;
    public ApplicationUser User { get; set; } = null!;

    // One Doctor → Many Patients
    public int DoctorId { get; set; }
    public Doctor Doctor { get; set; } = null!;

    public DateTime DateOfBirth { get; set; }
    public Gender Gender { get; set; }
    public string PhoneNumber { get; set; } = string.Empty;
    public string Diagnosis { get; set; } = string.Empty;
    public DateTime DischargeDate { get; set; }

    /// <summary>
    /// Doctor-assigned condition level. Drives the auto follow-up cadence
    /// (Stable=7d, Medium=3d, Critical=1d).
    /// </summary>
    public ConditionLevel ConditionLevel { get; set; } = ConditionLevel.Stable;

    /// <summary>UTC instant of the next "How are you feeling today?" message.</summary>
    public DateTime? NextFollowUpAt { get; set; }

    /// <summary>UTC instant of the most recent follow-up sent.</summary>
    public DateTime? LastFollowUpAt { get; set; }

    // One Patient → Many FamilyMembers
    public ICollection<FamilyMember> FamilyMembers { get; set; } = new List<FamilyMember>();

    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
    public ICollection<Prescription> Prescriptions { get; set; } = new List<Prescription>();
    public ICollection<PatientResponse> Responses { get; set; } = new List<PatientResponse>();
    public ICollection<PharmacyOrder> PharmacyOrders { get; set; } = new List<PharmacyOrder>();
    public ICollection<MedicalChatSession> MedicalChatSessions { get; set; } =
        new List<MedicalChatSession>();
}
