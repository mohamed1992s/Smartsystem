using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// Per-dose adherence record. Created lazily the first time a patient
/// taps Taken/Skipped/Delayed on a reminder, OR set to Missed by the
/// background worker if a dose is older than 1 hour and still Pending.
/// </summary>
public class MedicationLog
{
    public long MedicationLogId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int MedicationScheduleId { get; set; }
    public MedicationSchedule MedicationSchedule { get; set; } = null!;

    public long MedicationDoseId { get; set; }
    public MedicationDose MedicationDose { get; set; } = null!;

    public MedicationLogStatus Status { get; set; } = MedicationLogStatus.Pending;

    /// <summary>UTC of the actual user action (Taken/Skipped/Delayed).</summary>
    public DateTime? ActedAt { get; set; }

    public string? Notes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
