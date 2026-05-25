using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

/// <summary>
/// A single yes/no answer captured against a <see cref="FollowUpQuestion"/>.
/// </summary>
public class FollowUpAnswer
{
    public long FollowUpAnswerId { get; set; }

    public long FollowUpResponseId { get; set; }
    public FollowUpResponse FollowUpResponse { get; set; } = null!;

    public int FollowUpQuestionId { get; set; }
    public FollowUpQuestion FollowUpQuestion { get; set; } = null!;

    /// <summary>Snapshot of the question code at the moment of answering.</summary>
    public string QuestionCode { get; set; } = string.Empty;

    public YesNo Answer { get; set; }

    /// <summary>Points contributed by this answer to the total risk score.</summary>
    public int Points { get; set; }
}
