using System.ComponentModel.DataAnnotations;

namespace SPFS.Application.DTOs.MedicalEncyclopedia;

public class MedicalArticleCategoryDto
{
    public int Id { get; set; }
    public string NameEn { get; set; } = string.Empty;
    public string? NameAr { get; set; }
    public string? DescriptionEn { get; set; }
    public string? DescriptionAr { get; set; }
    public int ArticleCount { get; set; }
}

public class MedicalArticleListDto
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Summary { get; set; }
    public int CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public int? AuthorDoctorId { get; set; }
    public string? AuthorDoctorName { get; set; }
    public string? CoverImageUrl { get; set; }
    public string? Tags { get; set; }
    public bool IsPublished { get; set; }
    public DateTime? PublishedAt { get; set; }
    public int ViewCount { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}

public class MedicalArticleDetailsDto
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Summary { get; set; }
    public string Content { get; set; } = string.Empty;
    public int CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public int? AuthorDoctorId { get; set; }
    public string? AuthorDoctorName { get; set; }
    public string? CoverImageUrl { get; set; }
    public string? Tags { get; set; }
    public bool IsPublished { get; set; }
    public DateTime? PublishedAt { get; set; }
    public int ViewCount { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}

public class CreateMedicalArticleRequest
{
    [Required, MaxLength(200)] public string Title { get; set; } = string.Empty;
    [MaxLength(1000)] public string? Summary { get; set; }
    [Required, MinLength(1)] public string Content { get; set; } = string.Empty;
    [Required] public int CategoryId { get; set; }
    [MaxLength(2048)] public string? CoverImageUrl { get; set; }
    [MaxLength(1000)] public string? Tags { get; set; }
    public bool IsPublished { get; set; }
}

public class UpdateMedicalArticleRequest : CreateMedicalArticleRequest
{
}

public class CreateMedicalArticleCategoryRequest
{
    [Required, MaxLength(150)] public string NameEn { get; set; } = string.Empty;
    [MaxLength(150)] public string? NameAr { get; set; }
    [MaxLength(1000)] public string? DescriptionEn { get; set; }
    [MaxLength(1000)] public string? DescriptionAr { get; set; }
}

public class UpdateMedicalArticleCategoryRequest : CreateMedicalArticleCategoryRequest
{
    public bool IsActive { get; set; } = true;
}
