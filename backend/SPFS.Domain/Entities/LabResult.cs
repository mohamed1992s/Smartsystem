using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class LabResult
{
    public int Id { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public string TestName { get; set; } = string.Empty;
    public string ResultValue { get; set; } = string.Empty;
    public string? Unit { get; set; }
    public string? ReferenceRange { get; set; }
    public LabResultStatus Status { get; set; } = LabResultStatus.Pending;
    public string? LabName { get; set; }
    public DateTime TestDate { get; set; }
    public string? Notes { get; set; }
    public string? AttachmentUrl { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
