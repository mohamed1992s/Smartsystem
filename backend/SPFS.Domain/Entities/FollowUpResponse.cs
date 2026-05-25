using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// One submission by the patient (or their family) for a follow-up prompt.
/// Stores the high-level status, free-text comment, the computed risk
/// score, and the per-question yes/no answers.
///
/// Distinct from <see cref="PatientResponse"/> (which is the legacy simple
/// "Good / Not Good / Emergency" record). Both are kept so older flows
/// keep working while the new structured plan adds richer scoring.
/// </summary>
public class FollowUpResponse
{
    public long FollowUpResponseId { get; set; }

    public int FollowUpPlanId { get; set; }
    public FollowUpPlan FollowUpPlan { get; set; } = null!;

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public PatientResponseStatus Status { get; set; } = PatientResponseStatus.Good;

    public int RiskScore { get; set; }
    public RiskLevel RiskLevel { get; set; } = RiskLevel.Stable;

    public string? Comment { get; set; }

    /// <summary>True when submitted via Family-on-behalf-of-Patient flow.</summary>
    public bool SubmittedByFamily { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ICollection<FollowUpAnswer> Answers { get; set; } = new List<FollowUpAnswer>();
}
