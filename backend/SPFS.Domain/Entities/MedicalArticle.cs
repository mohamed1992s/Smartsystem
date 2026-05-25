namespace SPFS.Domain.Entities;

public class MedicalArticle
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Summary { get; set; }
    public string Content { get; set; } = string.Empty;

    public int CategoryId { get; set; }
    public MedicalArticleCategory Category { get; set; } = null!;

    public int? AuthorDoctorId { get; set; }
    public Doctor? AuthorDoctor { get; set; }

    public string? CoverImageUrl { get; set; }
    public string? Tags { get; set; }
    public bool IsPublished { get; set; }
    public DateTime? PublishedAt { get; set; }
    public int ViewCount { get; set; }
    public bool IsDeleted { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
