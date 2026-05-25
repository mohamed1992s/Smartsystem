namespace SPFS.Domain.Entities;

public class MedicalChatSession
{
    public int Id { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public string Title { get; set; } = string.Empty;
    public string? LatestSeverity { get; set; }
    public string? PrimarySpecialty { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public bool IsClosed { get; set; }

    public ICollection<MedicalChatMessage> Messages { get; set; } =
        new List<MedicalChatMessage>();
}
