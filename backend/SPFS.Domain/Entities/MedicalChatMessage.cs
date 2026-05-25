namespace SPFS.Domain.Entities;

public class MedicalChatMessage
{
    public int Id { get; set; }

    public int SessionId { get; set; }
    public MedicalChatSession Session { get; set; } = null!;

    public string SenderRole { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public string? Severity { get; set; }
    public string? SuggestedSpecialty { get; set; }
    public string? EmergencyAdvice { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
