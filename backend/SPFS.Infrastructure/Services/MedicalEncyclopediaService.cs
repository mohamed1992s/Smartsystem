using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.MedicalEncyclopedia;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class MedicalEncyclopediaService : IMedicalEncyclopediaService
{
    private const int MaxPageSize = 50;
    private readonly AppDbContext _db;

    public MedicalEncyclopediaService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<IReadOnlyList<MedicalArticleCategoryDto>> GetCategoriesAsync(
        CancellationToken ct = default)
    {
        return await _db.MedicalArticleCategories
            .AsNoTracking()
            .Where(c => c.IsActive)
            .OrderBy(c => c.NameEn)
            .Select(c => new MedicalArticleCategoryDto
            {
                Id = c.Id,
                NameEn = c.NameEn,
                NameAr = c.NameAr,
                DescriptionEn = c.DescriptionEn,
                DescriptionAr = c.DescriptionAr,
                ArticleCount = c.MedicalArticles.Count(a => a.IsPublished && !a.IsDeleted)
            })
            .ToListAsync(ct);
    }

    public async Task<IReadOnlyList<MedicalArticleListDto>> GetArticlesAsync(
        string? search,
        int? categoryId,
        int page,
        int pageSize,
        CancellationToken ct = default)
    {
        var query = ArticleQuery()
            .Where(a => a.IsPublished && a.Category.IsActive);

        if (categoryId.HasValue)
            query = query.Where(a => a.CategoryId == categoryId.Value);

        search = search?.Trim();
        if (!string.IsNullOrWhiteSpace(search))
        {
            var like = $"%{search}%";
            query = query.Where(a =>
                EF.Functions.Like(a.Title, like)
                || (a.Summary != null && EF.Functions.Like(a.Summary, like))
                || (a.Tags != null && EF.Functions.Like(a.Tags, like)));
        }

        var safePage = Math.Max(1, page);
        var safePageSize = Math.Clamp(pageSize <= 0 ? 20 : pageSize, 1, MaxPageSize);

        var articles = await query
            .OrderByDescending(a => a.PublishedAt ?? a.CreatedAt)
            .Skip((safePage - 1) * safePageSize)
            .Take(safePageSize)
            .ToListAsync(ct);

        return articles.Select(MapList).ToList();
    }

    public async Task<MedicalArticleDetailsDto> GetArticleDetailsAsync(
        int id,
        string? callerUserId,
        bool isPatient,
        bool isAdmin,
        CancellationToken ct = default)
    {
        var article = await ArticleQuery(tracking: true)
            .FirstOrDefaultAsync(a => a.Id == id, ct)
            ?? throw new NotFoundException("Medical article not found.");

        if (!article.IsPublished || !article.Category.IsActive)
            await EnsureCanManageArticleAsync(callerUserId, isAdmin, article, ct);

        if (article.IsPublished && isPatient)
        {
            article.ViewCount += 1;
            await _db.SaveChangesAsync(ct);
        }

        return MapDetails(article);
    }

    public async Task<IReadOnlyList<MedicalArticleListDto>> GetMyArticlesAsync(
        string callerUserId,
        bool isAdmin,
        CancellationToken ct = default)
    {
        var query = ArticleQuery();
        if (!isAdmin)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            query = query.Where(a => a.AuthorDoctorId == doctor.DoctorId);
        }

        var articles = await query
            .OrderByDescending(a => a.UpdatedAt ?? a.CreatedAt)
            .ToListAsync(ct);

        return articles.Select(MapList).ToList();
    }

    public async Task<MedicalArticleDetailsDto> CreateArticleAsync(
        string callerUserId,
        bool isAdmin,
        CreateMedicalArticleRequest request,
        CancellationToken ct = default)
    {
        var authorDoctorId = await ResolveAuthorDoctorIdAsync(callerUserId, isAdmin, ct);
        await EnsureActiveCategoryAsync(request.CategoryId, ct);
        var now = DateTime.UtcNow;

        var article = new MedicalArticle
        {
            Title = CleanRequired(request.Title, "Title", 200),
            Summary = CleanOptional(request.Summary, 1000),
            Content = CleanRequired(request.Content, "Content", null),
            CategoryId = request.CategoryId,
            AuthorDoctorId = authorDoctorId,
            CoverImageUrl = CleanOptional(request.CoverImageUrl, 2048),
            Tags = CleanOptional(request.Tags, 1000),
            IsPublished = request.IsPublished,
            PublishedAt = request.IsPublished ? now : null,
            CreatedAt = now
        };

        _db.MedicalArticles.Add(article);
        await _db.SaveChangesAsync(ct);

        return await LoadDetailsAsync(article.Id, ct);
    }

    public async Task<MedicalArticleDetailsDto> UpdateArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        UpdateMedicalArticleRequest request,
        CancellationToken ct = default)
    {
        var article = await ArticleQuery(tracking: true)
            .FirstOrDefaultAsync(a => a.Id == id, ct)
            ?? throw new NotFoundException("Medical article not found.");

        await EnsureCanManageArticleAsync(callerUserId, isAdmin, article, ct);
        await EnsureActiveCategoryAsync(request.CategoryId, ct);

        var now = DateTime.UtcNow;
        article.Title = CleanRequired(request.Title, "Title", 200);
        article.Summary = CleanOptional(request.Summary, 1000);
        article.Content = CleanRequired(request.Content, "Content", null);
        article.CategoryId = request.CategoryId;
        article.CoverImageUrl = CleanOptional(request.CoverImageUrl, 2048);
        article.Tags = CleanOptional(request.Tags, 1000);
        article.UpdatedAt = now;

        if (request.IsPublished && !article.IsPublished)
            article.PublishedAt = now;
        else if (!request.IsPublished)
            article.PublishedAt = null;

        article.IsPublished = request.IsPublished;

        await _db.SaveChangesAsync(ct);
        return await LoadDetailsAsync(article.Id, ct);
    }

    public async Task<MedicalArticleDetailsDto> PublishArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        CancellationToken ct = default)
    {
        var article = await ArticleQuery(tracking: true)
            .FirstOrDefaultAsync(a => a.Id == id, ct)
            ?? throw new NotFoundException("Medical article not found.");

        await EnsureCanManageArticleAsync(callerUserId, isAdmin, article, ct);

        if (!article.Category.IsActive)
            throw new AppException("Cannot publish an article in an inactive category.");

        var now = DateTime.UtcNow;
        article.IsPublished = true;
        article.PublishedAt ??= now;
        article.UpdatedAt = now;

        await _db.SaveChangesAsync(ct);
        return MapDetails(article);
    }

    public async Task<MedicalArticleDetailsDto> UnpublishArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        CancellationToken ct = default)
    {
        var article = await ArticleQuery(tracking: true)
            .FirstOrDefaultAsync(a => a.Id == id, ct)
            ?? throw new NotFoundException("Medical article not found.");

        await EnsureCanManageArticleAsync(callerUserId, isAdmin, article, ct);

        article.IsPublished = false;
        article.PublishedAt = null;
        article.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync(ct);
        return MapDetails(article);
    }

    public async Task DeleteArticleAsync(
        string callerUserId,
        bool isAdmin,
        int id,
        CancellationToken ct = default)
    {
        var article = await _db.MedicalArticles
            .FirstOrDefaultAsync(a => a.Id == id && !a.IsDeleted, ct)
            ?? throw new NotFoundException("Medical article not found.");

        await EnsureCanManageArticleAsync(callerUserId, isAdmin, article, ct);

        article.IsDeleted = true;
        article.IsPublished = false;
        article.PublishedAt = null;
        article.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync(ct);
    }

    public async Task<MedicalArticleCategoryDto> CreateCategoryAsync(
        CreateMedicalArticleCategoryRequest request,
        CancellationToken ct = default)
    {
        var category = new MedicalArticleCategory
        {
            NameEn = CleanRequired(request.NameEn, "Category name", 150),
            NameAr = CleanOptional(request.NameAr, 150),
            DescriptionEn = CleanOptional(request.DescriptionEn, 1000),
            DescriptionAr = CleanOptional(request.DescriptionAr, 1000),
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        _db.MedicalArticleCategories.Add(category);
        await _db.SaveChangesAsync(ct);

        return MapCategory(category, 0);
    }

    public async Task<MedicalArticleCategoryDto> UpdateCategoryAsync(
        int id,
        UpdateMedicalArticleCategoryRequest request,
        CancellationToken ct = default)
    {
        var category = await _db.MedicalArticleCategories
            .FirstOrDefaultAsync(c => c.Id == id, ct)
            ?? throw new NotFoundException("Medical article category not found.");

        category.NameEn = CleanRequired(request.NameEn, "Category name", 150);
        category.NameAr = CleanOptional(request.NameAr, 150);
        category.DescriptionEn = CleanOptional(request.DescriptionEn, 1000);
        category.DescriptionAr = CleanOptional(request.DescriptionAr, 1000);
        category.IsActive = request.IsActive;
        category.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync(ct);

        var count = await _db.MedicalArticles
            .CountAsync(a => a.CategoryId == id && a.IsPublished && !a.IsDeleted, ct);
        return MapCategory(category, count);
    }

    public async Task DeactivateCategoryAsync(int id, CancellationToken ct = default)
    {
        var category = await _db.MedicalArticleCategories
            .FirstOrDefaultAsync(c => c.Id == id, ct)
            ?? throw new NotFoundException("Medical article category not found.");

        category.IsActive = false;
        category.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync(ct);
    }

    private IQueryable<MedicalArticle> ArticleQuery(bool tracking = false)
    {
        var query = _db.MedicalArticles
            .Include(a => a.Category)
            .Include(a => a.AuthorDoctor).ThenInclude(d => d.User)
            .Where(a => !a.IsDeleted);

        return tracking ? query : query.AsNoTracking();
    }

    private async Task<MedicalArticleDetailsDto> LoadDetailsAsync(int id, CancellationToken ct)
    {
        var article = await ArticleQuery()
            .FirstAsync(a => a.Id == id, ct);
        return MapDetails(article);
    }

    private async Task<int?> ResolveAuthorDoctorIdAsync(
        string callerUserId,
        bool isAdmin,
        CancellationToken ct)
    {
        var doctor = await _db.Doctors
            .AsNoTracking()
            .FirstOrDefaultAsync(d => d.UserId == callerUserId, ct);

        if (doctor != null)
            return doctor.DoctorId;

        if (isAdmin)
            return null;

        throw new ForbiddenException("Caller is not a registered doctor.");
    }

    private async Task EnsureCanManageArticleAsync(
        string? callerUserId,
        bool isAdmin,
        MedicalArticle article,
        CancellationToken ct)
    {
        if (isAdmin)
            return;

        if (string.IsNullOrWhiteSpace(callerUserId))
            throw new ForbiddenException("You are not allowed to manage this article.");

        var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
        if (article.AuthorDoctorId == doctor.DoctorId)
            return;

        throw new ForbiddenException("You are not allowed to manage this article.");
    }

    private async Task<Doctor> GetDoctorByUserIdAsync(string callerUserId, CancellationToken ct) =>
        await _db.Doctors.AsNoTracking().FirstOrDefaultAsync(d => d.UserId == callerUserId, ct)
        ?? throw new ForbiddenException("Caller is not a registered doctor.");

    private async Task EnsureActiveCategoryAsync(int categoryId, CancellationToken ct)
    {
        var exists = await _db.MedicalArticleCategories
            .AnyAsync(c => c.Id == categoryId && c.IsActive, ct);

        if (!exists)
            throw new NotFoundException("Active medical article category not found.");
    }

    private static string CleanRequired(string? value, string fieldName, int? maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new AppException($"{fieldName} is required.");

        var trimmed = value.Trim();
        if (maxLength.HasValue && trimmed.Length > maxLength.Value)
            throw new AppException($"{fieldName} must be {maxLength.Value} characters or fewer.");

        return trimmed;
    }

    private static string? CleanOptional(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;

        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }

    private static MedicalArticleCategoryDto MapCategory(
        MedicalArticleCategory category,
        int articleCount) => new()
    {
        Id = category.Id,
        NameEn = category.NameEn,
        NameAr = category.NameAr,
        DescriptionEn = category.DescriptionEn,
        DescriptionAr = category.DescriptionAr,
        ArticleCount = articleCount
    };

    private static MedicalArticleListDto MapList(MedicalArticle article) => new()
    {
        Id = article.Id,
        Title = article.Title,
        Summary = article.Summary,
        CategoryId = article.CategoryId,
        CategoryName = article.Category.NameEn,
        AuthorDoctorId = article.AuthorDoctorId,
        AuthorDoctorName = article.AuthorDoctor?.User.FullName,
        CoverImageUrl = article.CoverImageUrl,
        Tags = article.Tags,
        IsPublished = article.IsPublished,
        PublishedAt = article.PublishedAt,
        ViewCount = article.ViewCount,
        CreatedAt = article.CreatedAt,
        UpdatedAt = article.UpdatedAt
    };

    private static MedicalArticleDetailsDto MapDetails(MedicalArticle article) => new()
    {
        Id = article.Id,
        Title = article.Title,
        Summary = article.Summary,
        Content = article.Content,
        CategoryId = article.CategoryId,
        CategoryName = article.Category.NameEn,
        AuthorDoctorId = article.AuthorDoctorId,
        AuthorDoctorName = article.AuthorDoctor?.User.FullName,
        CoverImageUrl = article.CoverImageUrl,
        Tags = article.Tags,
        IsPublished = article.IsPublished,
        PublishedAt = article.PublishedAt,
        ViewCount = article.ViewCount,
        CreatedAt = article.CreatedAt,
        UpdatedAt = article.UpdatedAt
    };
}
