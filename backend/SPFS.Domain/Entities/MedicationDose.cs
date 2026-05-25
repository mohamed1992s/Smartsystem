namespace SPFS.Domain.Entities;

/// <summary>
/// A concrete dose due at a specific UTC instant. Generated automatically
/// when the prescription is created by spreading <c>TimesPerDay</c> evenly
/// across the day for every day in the [StartDate, EndDate] range.
/// The <see cref="MedicationReminderWorker"/> sends a notification once
/// per row and flips <see cref="ReminderSent"/> to true so reminders are
/// never duplicated.
/// </summary>
public class MedicationDose
{
    public long MedicationDoseId { get; set; }

    public int MedicationScheduleId { get; set; }
    public MedicationSchedule MedicationSchedule { get; set; } = null!;

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    /// <summary>UTC instant the patient should take this dose.</summary>
    public DateTime ScheduledAt { get; set; }

    public bool ReminderSent { get; set; }
    public DateTime? ReminderSentAt { get; set; }

    public bool Taken { get; set; }
    public DateTime? TakenAt { get; set; }
}
