namespace SPFS.Domain.Entities;

/// <summary>
/// One medicine inside a <see cref="Prescription"/>.
/// The <see cref="TimesPerDay"/> together with <see cref="StartDate"/> /
/// <see cref="EndDate"/> are exploded into structured <see cref="MedicationDose"/>
/// rows so the reminder worker can simply scan a "next dose at" index.
/// </summary>
public class MedicationSchedule
{
    public int MedicationScheduleId { get; set; }

    public int PrescriptionId { get; set; }
    public Prescription Prescription { get; set; } = null!;

    public string MedicineName { get; set; } = string.Empty;

    /// <summary>Free-text dosage (e.g. "1 tablet", "10 mg").</summary>
    public string DosageAmount { get; set; } = string.Empty;

    /// <summary>How many doses per day (e.g. 2 for "twice daily").</summary>
    public int TimesPerDay { get; set; }

    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }

    public string Notes { get; set; } = string.Empty;

    public ICollection<MedicationDose> Doses { get; set; } = new List<MedicationDose>();
}
