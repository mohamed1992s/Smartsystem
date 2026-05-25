using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.FollowUpModule;

// ───────────────────────── Doctor → create / manage plan ─────────────────────────

public class CreateFollowUpPlanCommand
{
    public int PatientId { get; set; }
    public RiskLevel RiskLevel { get; set; } = RiskLevel.Stable;

    /// <summary>7 / 14 / 30 / custom.</summary>
    public int DurationDays { get; set; } = 7;

    public string? Notes { get; set; }

    /// <summary>Optional extra yes/no questions (built-ins are added automatically).</summary>
    public List<FollowUpQuestionInput> ExtraQuestions { get; set; } = new();
}

public class FollowUpQuestionInput
{
    public string Code { get; set; } = string.Empty;
    public string Text { get; set; } = string.Empty;
    public bool IsRequired { get; set; } = true;
}

public class UpdateFollowUpPlanCommand
{
    public RiskLevel? RiskLevel { get; set; }
    public int? DurationDays { get; set; }
    public string? Notes { get; set; }
}

public class FollowUpPlanDto
{
    public int FollowUpPlanId { get; set; }
    public int PatientId { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int DoctorId { get; set; }
    public RiskLevel RiskLevel { get; set; }
    public int DurationDays { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public FollowUpPlanStatus Status { get; set; }
    public DateTime? NextPromptAt { get; set; }
    public DateTime? LastPromptAt { get; set; }
    public string? Notes { get; set; }
    public List<FollowUpQuestionDto> Questions { get; set; } = new();
}

public class FollowUpQuestionDto
{
    public int FollowUpQuestionId { get; set; }
    public string Code { get; set; } = string.Empty;
    public string Text { get; set; } = string.Empty;
    public int SortOrder { get; set; }
    public bool IsRequired { get; set; }
}

// ───────────────────────── Patient → submit response ─────────────────────────

public class SubmitFollowUpResponseCommand
{
    public int FollowUpPlanId { get; set; }
    public PatientResponseStatus Status { get; set; } = PatientResponseStatus.Good;
    public string? Comment { get; set; }
    public List<FollowUpAnswerInput> Answers { get; set; } = new();
}

public class FollowUpAnswerInput
{
    public int FollowUpQuestionId { get; set; }
    public string QuestionCode { get; set; } = string.Empty;
    public YesNo Answer { get; set; }
}

public class FollowUpResponseDto
{
    public long FollowUpResponseId { get; set; }
    public int FollowUpPlanId { get; set; }
    public int PatientId { get; set; }
    public PatientResponseStatus Status { get; set; }
    public int RiskScore { get; set; }
    public RiskLevel RiskLevel { get; set; }
    public string? Comment { get; set; }
    public bool SubmittedByFamily { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<FollowUpAnswerDto> Answers { get; set; } = new();
}

public class FollowUpAnswerDto
{
    public int FollowUpQuestionId { get; set; }
    public string QuestionCode { get; set; } = string.Empty;
    public YesNo Answer { get; set; }
    public int Points { get; set; }
}
