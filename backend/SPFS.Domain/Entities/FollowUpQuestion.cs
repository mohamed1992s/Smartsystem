namespace SPFS.Domain.Entities;

/// <summary>
/// A custom yes/no question authored by the doctor on a follow-up plan.
/// Four built-ins are seeded automatically (fever, pain, took medication,
/// need help) but doctors can append more (e.g. "Do you have shortness of
/// breath?").
/// </summary>
public class FollowUpQuestion
{
    public int FollowUpQuestionId { get; set; }

    public int FollowUpPlanId { get; set; }
    public FollowUpPlan FollowUpPlan { get; set; } = null!;

    /// <summary>
    /// Stable code used by the rule-based scoring engine. Built-ins:
    /// "fever", "pain", "medication_taken", "need_help". Custom doctor
    /// questions use "custom_{n}".
    /// </summary>
    public string Code { get; set; } = string.Empty;

    public string Text { get; set; } = string.Empty;

    /// <summary>Display order on the patient form.</summary>
    public int SortOrder { get; set; }

    /// <summary>If true the question must be answered.</summary>
    public bool IsRequired { get; set; } = true;
}
