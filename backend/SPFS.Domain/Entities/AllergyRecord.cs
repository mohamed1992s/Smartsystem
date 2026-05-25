using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class AllergyRecord
{
    public int Id { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public string Allergen { get; set; } = string.Empty;
    public string Reaction { get; set; } = string.Empty;
    public AllergySeverity Severity { get; set; } = AllergySeverity.Mild;
    public string? Notes { get; set; }
    public DateTime RecordedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
