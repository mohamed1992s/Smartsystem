using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.FollowUpModule;

/// <summary>
/// Bundle returned by GET /api/schedules/patient/{patientId}.
/// The Flutter app uses this to (re)build local notification schedules
/// without ever touching server-side push (no Firebase).
/// </summary>
public class PatientScheduleSyncDto
{
    public int PatientId { get; set; }
    public DateTime GeneratedAt { get; set; } = DateTime.UtcNow;

    public List<ScheduledFollowUpDto> FollowUps { get; set; } = new();
    public List<ScheduledMedicationDoseDto> Medications { get; set; } = new();
}

public class ScheduledFollowUpDto
{
    public int FollowUpPlanId { get; set; }
    public DateTime ScheduledAt { get; set; }
    public string Title { get; set; } = "How are you feeling today?";
    public string Body { get; set; } = "Tap to answer your follow-up check-in.";
}

public class ScheduledMedicationDoseDto
{
    public long MedicationDoseId { get; set; }
    public int MedicationScheduleId { get; set; }
    public string MedicineName { get; set; } = string.Empty;
    public string DosageAmount { get; set; } = string.Empty;
    public DateTime ScheduledAt { get; set; }
}
