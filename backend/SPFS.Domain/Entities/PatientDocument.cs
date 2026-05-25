using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class PatientDocument
{
    public int Id { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public string Title { get; set; } = string.Empty;
    public PatientDocumentType DocumentType { get; set; } = PatientDocumentType.Other;
    public string FileName { get; set; } = string.Empty;
    public string FileUrl { get; set; } = string.Empty;
    public DateTime UploadedAt { get; set; } = DateTime.UtcNow;

    public string? UploadedByUserId { get; set; }
    public ApplicationUser? UploadedByUser { get; set; }

    public string? Notes { get; set; }
}
