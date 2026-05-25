using System.ComponentModel.DataAnnotations;

namespace SPFS.Application.DTOs.MedicalChat;

public class CreateMedicalChatSessionRequest
{
    [MaxLength(200)]
    public string? Title { get; set; }
}

public class MedicalChatSessionDto
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? LatestSeverity { get; set; }
    public string? PrimarySpecialty { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}

public class MedicalChatMessageDto
{
    public int Id { get; set; }
    public int SessionId { get; set; }
    public string SenderRole { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public string? Severity { get; set; }
    public string? SuggestedSpecialty { get; set; }
    public string? EmergencyAdvice { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class SendMedicalChatMessageRequest
{
    [Required]
    [MaxLength(2000)]
    public string Message { get; set; } = string.Empty;
}

public class MedicalChatResponseDto
{
    public string Reply { get; set; } = string.Empty;
    public string PrimarySpecialty { get; set; } = string.Empty;
    public IReadOnlyList<string> SuggestedSpecialties { get; set; } =
        Array.Empty<string>();
    public string Severity { get; set; } = "normal";
    public string? EmergencyAdvice { get; set; }
    public IReadOnlyList<string> FollowUpQuestions { get; set; } =
        Array.Empty<string>();
    public string? AmbulanceNumber { get; set; }
    public bool? FallbackUsed { get; set; }
    public string? FallbackReason { get; set; }
}

public class MedicalChatProviderResult
{
    public bool Succeeded { get; set; }
    public MedicalChatResponseDto? Response { get; set; }
    public string? FailureReason { get; set; }

    public static MedicalChatProviderResult Success(MedicalChatResponseDto response) =>
        new() { Succeeded = true, Response = response };

    public static MedicalChatProviderResult Failure(string reason) =>
        new() { Succeeded = false, FailureReason = reason };
}

public class MedicalChatSessionDetailsDto
{
    public MedicalChatSessionDto Session { get; set; } = new();
    public IReadOnlyList<MedicalChatMessageDto> Messages { get; set; } =
        Array.Empty<MedicalChatMessageDto>();
}

public class MedicalChatDebugConfigDto
{
    public string Provider { get; set; } = string.Empty;
    public string Model { get; set; } = string.Empty;
    public bool ApiKeyConfigured { get; set; }
    public string BaseUrl { get; set; } = string.Empty;
    public string EmergencyPhoneNumber { get; set; } = "123";
    public string Environment { get; set; } = string.Empty;
}

public class MedicalChatDebugTestRequest
{
    [Required]
    [MaxLength(2000)]
    public string Message { get; set; } = string.Empty;
}

public class MedicalChatDebugTestResponseDto
{
    public bool Success { get; set; }
    public bool AiUsed { get; set; }
    public bool ClaudeUsed { get; set; }
    public bool FallbackUsed { get; set; }
    public string? FallbackReason { get; set; }
    public string Reply { get; set; } = string.Empty;
    public string Severity { get; set; } = string.Empty;
    public string PrimarySpecialty { get; set; } = string.Empty;
    public MedicalChatResponseDto Response { get; set; } = new();
}
