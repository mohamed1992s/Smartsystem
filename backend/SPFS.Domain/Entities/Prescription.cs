namespace SPFS.Domain.Entities;

/// <summary>
/// Digital prescription ("Roshata") issued by a Doctor to a Patient.
/// A prescription may contain one or more <see cref="MedicationSchedule"/> rows
/// (one per medicine). Each schedule explodes into <see cref="MedicationDose"/>
/// rows that drive the medication-reminder background worker.
/// </summary>
public class Prescription
{
    public int PrescriptionId { get; set; }

    public int DoctorId { get; set; }
    public Doctor Doctor { get; set; } = null!;

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public DateTime IssuedAt { get; set; } = DateTime.UtcNow;
    public string Notes { get; set; } = string.Empty;

    public ICollection<MedicationSchedule> Medications { get; set; } = new List<MedicationSchedule>();
}
