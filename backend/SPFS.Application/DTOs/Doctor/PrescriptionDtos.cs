using System.ComponentModel.DataAnnotations;

namespace SPFS.Application.DTOs.Doctor;

public class CreatePrescriptionCommand
{
    [Required] public int PatientId { get; set; }
    [MaxLength(4000)] public string Notes { get; set; } = string.Empty;

    [Required, MinLength(1)]
    public List<MedicationItemDto> Medications { get; set; } = new();
}

public class MedicationItemDto
{
    [Required, MaxLength(200)] public string MedicineName { get; set; } = string.Empty;

    /// <summary>Free-text dosage amount, e.g. "1 tablet", "10 mg".</summary>
    [Required, MaxLength(100)] public string DosageAmount { get; set; } = string.Empty;

    /// <summary>How many times per day to take the dose. Must be 1..24.</summary>
    [Range(1, 24)] public int TimesPerDay { get; set; }

    [Required] public DateTime StartDate { get; set; }
    [Required] public DateTime EndDate { get; set; }

    [MaxLength(1000)] public string Notes { get; set; } = string.Empty;
}

public class PrescriptionDto
{
    public int PrescriptionId { get; set; }
    public int DoctorId { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public DateTime IssuedAt { get; set; }
    public string Notes { get; set; } = string.Empty;
    public List<MedicationScheduleDto> Medications { get; set; } = new();
}

public class MedicationScheduleDto
{
    public int MedicationScheduleId { get; set; }
    public string MedicineName { get; set; } = string.Empty;
    public string DosageAmount { get; set; } = string.Empty;
    public int TimesPerDay { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public string Notes { get; set; } = string.Empty;

    /// <summary>The expanded structured intake times (UTC).</summary>
    public List<DateTime> ScheduledTimes { get; set; } = new();
}
