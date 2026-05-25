using SPFS.Application.DTOs.MedicalEncyclopedia;

namespace SPFS.Application.Interfaces;

public interface IMedicalEncyclopediaService
{
    Task<IReadOnlyList<MedicalArticleCategoryDto>> GetCategoriesAsync(CancellationToken ct = default);

    Task<IReadOnlyList<MedicalArticleListDto>> GetArticlesAsync(
        string? search,
        int? categoryId,
        int page,
        int pageSize,
        CancellationToken ct = default);

    Task<MedicalArticleDetailsDto> GetArticleDetailsAsync(
        int id,
        string? callerUserId,
        bool isPatient,
        bool isAdmin,
        CancellationToken ct = default);

    Task<IReadOnlyList<MedicalArticleListDto>> GetMyArticlesAsync(
        string callerUserId,
        bool isAdmin,
        CancellationToken ct = default);

    Task<MedicalArticleDetailsDto> CreateArticleAsync(
        string callerUserId,
        bool isAdmin,
        CreateMedicalArticleRequest request,
        CancellationToken ct = default);

    Task<MedicalArticleDetailsDto> UpdateArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        UpdateMedicalArticleRequest request,
        CancellationToken ct = default);

    Task<MedicalArticleDetailsDto> PublishArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        CancellationToken ct = default);

    Task<MedicalArticleDetailsDto> UnpublishArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        CancellationToken ct = default);

    Task DeleteArticleAsync(string callerUserId, bool isAdmin, int id, CancellationToken ct = default);

    Task<MedicalArticleCategoryDto> CreateCategoryAsync(
        CreateMedicalArticleCategoryRequest request,
        CancellationToken ct = default);

    Task<MedicalArticleCategoryDto> UpdateCategoryAsync(
        int id,
        UpdateMedicalArticleCategoryRequest request,
        CancellationToken ct = default);

    Task DeactivateCategoryAsync(int id, CancellationToken ct = default);
}
