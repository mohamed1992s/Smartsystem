using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.FollowUpModule;

public class MarkMedicationCommand
{
    public long MedicationDoseId { get; set; }
    public MedicationLogStatus Status { get; set; } = MedicationLogStatus.Taken;
    public string? Notes { get; set; }
}

public class MedicationLogDto
{
    public long MedicationLogId { get; set; }
    public long MedicationDoseId { get; set; }
    public int MedicationScheduleId { get; set; }
    public string MedicineName { get; set; } = string.Empty;
    public string DosageAmount { get; set; } = string.Empty;
    public DateTime ScheduledAt { get; set; }
    public MedicationLogStatus Status { get; set; }
    public DateTime? ActedAt { get; set; }
    public string? Notes { get; set; }
}

public class MedicationAdherenceSummaryDto
{
    public int PatientId { get; set; }
    public int TotalDoses { get; set; }
    public int Taken { get; set; }
    public int Skipped { get; set; }
    public int Delayed { get; set; }
    public int Missed { get; set; }
    public int Pending { get; set; }
    /// <summary>Taken / (Total - Pending) as a percentage 0-100.</summary>
    public double AdherencePercent { get; set; }
}
