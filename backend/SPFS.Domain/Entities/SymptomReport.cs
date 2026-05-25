using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class SymptomReport
{
    public int ReportId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public DateTime ReportDate { get; set; } = DateTime.UtcNow;
    public string Description { get; set; } = string.Empty;
    public SymptomSeverity Severity { get; set; }
}
