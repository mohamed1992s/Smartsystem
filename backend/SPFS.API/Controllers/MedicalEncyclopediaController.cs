using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.MedicalEncyclopedia;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/medical-encyclopedia")]
public class MedicalEncyclopediaController : ControllerBase
{
    private const string DoctorOrAdminRoles = RoleNames.Doctor + "," + RoleNames.ServiceManagement;

    private readonly IMedicalEncyclopediaService _encyclopedia;

    public MedicalEncyclopediaController(IMedicalEncyclopediaService encyclopedia)
    {
        _encyclopedia = encyclopedia;
    }

    private string? UserId => User.FindFirstValue(ClaimTypes.NameIdentifier);
    private string RequiredUserId => UserId!;
    private bool IsPatient => User.IsInRole(RoleNames.Patient);
    private bool IsAdmin => User.IsInRole(RoleNames.ServiceManagement);

    [HttpGet("categories")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicalArticleCategoryDto>>), 200)]
    public async Task<IActionResult> GetCategories(CancellationToken ct)
    {
        var data = await _encyclopedia.GetCategoriesAsync(ct);
        return Ok(ApiResponse<IReadOnlyList<MedicalArticleCategoryDto>>.Ok(data));
    }

    [HttpGet("articles")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicalArticleListDto>>), 200)]
    public async Task<IActionResult> GetArticles(
        [FromQuery] string? search,
        [FromQuery] int? categoryId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken ct = default)
    {
        var data = await _encyclopedia.GetArticlesAsync(search, categoryId, page, pageSize, ct);
        return Ok(ApiResponse<IReadOnlyList<MedicalArticleListDto>>.Ok(data));
    }

    [HttpGet("articles/{id:int}")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleDetailsDto>), 200)]
    public async Task<IActionResult> GetArticle(int id, CancellationToken ct)
    {
        var data = await _encyclopedia.GetArticleDetailsAsync(id, UserId, IsPatient, IsAdmin, ct);
        return Ok(ApiResponse<MedicalArticleDetailsDto>.Ok(data));
    }

    [HttpGet("doctor/my-articles")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicalArticleListDto>>), 200)]
    public async Task<IActionResult> GetMyArticles(CancellationToken ct)
    {
        var data = await _encyclopedia.GetMyArticlesAsync(RequiredUserId, IsAdmin, ct);
        return Ok(ApiResponse<IReadOnlyList<MedicalArticleListDto>>.Ok(data));
    }

    [HttpPost("articles")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleDetailsDto>), 200)]
    public async Task<IActionResult> CreateArticle(
        [FromBody] CreateMedicalArticleRequest request,
        CancellationToken ct)
    {
        var data = await _encyclopedia.CreateArticleAsync(RequiredUserId, IsAdmin, request, ct);
        return Ok(ApiResponse<MedicalArticleDetailsDto>.Ok(data, "Medical article created."));
    }

    [HttpPut("articles/{id:int}")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleDetailsDto>), 200)]
    public async Task<IActionResult> UpdateArticle(
        int id,
        [FromBody] UpdateMedicalArticleRequest request,
        CancellationToken ct)
    {
        var data = await _encyclopedia.UpdateArticleAsync(RequiredUserId, IsAdmin, id, request, ct);
        return Ok(ApiResponse<MedicalArticleDetailsDto>.Ok(data, "Medical article updated."));
    }

    [HttpPatch("articles/{id:int}/publish")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleDetailsDto>), 200)]
    public async Task<IActionResult> PublishArticle(int id, CancellationToken ct)
    {
        var data = await _encyclopedia.PublishArticleAsync(RequiredUserId, IsAdmin, id, ct);
        return Ok(ApiResponse<MedicalArticleDetailsDto>.Ok(data, "Medical article published."));
    }

    [HttpPatch("articles/{id:int}/unpublish")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleDetailsDto>), 200)]
    public async Task<IActionResult> UnpublishArticle(int id, CancellationToken ct)
    {
        var data = await _encyclopedia.UnpublishArticleAsync(RequiredUserId, IsAdmin, id, ct);
        return Ok(ApiResponse<MedicalArticleDetailsDto>.Ok(data, "Medical article unpublished."));
    }

    [HttpDelete("articles/{id:int}")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> DeleteArticle(int id, CancellationToken ct)
    {
        await _encyclopedia.DeleteArticleAsync(RequiredUserId, IsAdmin, id, ct);
        return Ok(ApiResponse<object>.Ok(new { }, "Medical article deleted."));
    }

    [HttpPost("categories")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleCategoryDto>), 200)]
    public async Task<IActionResult> CreateCategory(
        [FromBody] CreateMedicalArticleCategoryRequest request,
        CancellationToken ct)
    {
        var data = await _encyclopedia.CreateCategoryAsync(request, ct);
        return Ok(ApiResponse<MedicalArticleCategoryDto>.Ok(data, "Medical article category created."));
    }

    [HttpPut("categories/{id:int}")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<MedicalArticleCategoryDto>), 200)]
    public async Task<IActionResult> UpdateCategory(
        int id,
        [FromBody] UpdateMedicalArticleCategoryRequest request,
        CancellationToken ct)
    {
        var data = await _encyclopedia.UpdateCategoryAsync(id, request, ct);
        return Ok(ApiResponse<MedicalArticleCategoryDto>.Ok(data, "Medical article category updated."));
    }

    [HttpPatch("categories/{id:int}/deactivate")]
    [Authorize(Roles = DoctorOrAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> DeactivateCategory(int id, CancellationToken ct)
    {
        await _encyclopedia.DeactivateCategoryAsync(id, ct);
        return Ok(ApiResponse<object>.Ok(new { }, "Medical article category deactivated."));
    }
}
