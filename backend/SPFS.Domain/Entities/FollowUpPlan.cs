using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// A doctor-authored post-discharge follow-up plan for a single patient.
/// Drives:
///   • the cadence of "How are you feeling?" prompts (daily / 2x daily / every-6h)
///   • which structured questions the patient sees
///   • the active window during which the worker generates check-in slots
///
/// Frequency is derived from <see cref="RiskLevel"/>:
///   Stable    → 1 / day  (08:00 local)
///   Moderate  → 2 / day  (08:00, 20:00)
///   Critical  → 4 / day  (every 6h: 00, 06, 12, 18)
/// </summary>
public class FollowUpPlan
{
    public int FollowUpPlanId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int DoctorId { get; set; }
    public Doctor Doctor { get; set; } = null!;

    /// <summary>
    /// Risk level the doctor stamped on the plan at creation. Used as the
    /// FREQUENCY driver. Independent of the per-response computed
    /// <see cref="RiskAlert.RiskLevel"/>.
    /// </summary>
    public RiskLevel RiskLevel { get; set; } = RiskLevel.Stable;

    /// <summary>Total active days (7 / 14 / 30 / custom).</summary>
    public int DurationDays { get; set; } = 7;

    public DateTime StartDate { get; set; } = DateTime.UtcNow;
    public DateTime EndDate { get; set; } = DateTime.UtcNow.AddDays(7);

    public FollowUpPlanStatus Status { get; set; } = FollowUpPlanStatus.Active;

    /// <summary>UTC of the next prompt the worker should emit. Null when paused/ended.</summary>
    public DateTime? NextPromptAt { get; set; }
    public DateTime? LastPromptAt { get; set; }

    public string? Notes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ICollection<FollowUpQuestion> Questions { get; set; } = new List<FollowUpQuestion>();
    public ICollection<FollowUpResponse> Responses { get; set; } = new List<FollowUpResponse>();
}
