using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Profile;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/profile")]
[Authorize]
public class ProfileController : ControllerBase
{
    private const long MaxAvatarBytes = 5 * 1024 * 1024;

    private static readonly HashSet<string> AllowedAvatarExtensions =
        new(StringComparer.OrdinalIgnoreCase) { ".jpg", ".jpeg", ".png", ".webp" };

    private static readonly HashSet<string> AllowedAvatarContentTypes =
        new(StringComparer.OrdinalIgnoreCase) { "image/jpeg", "image/png", "image/webp" };

    private readonly IProfileMenuService _profileMenu;
    private readonly IWebHostEnvironment _environment;

    public ProfileController(IProfileMenuService profileMenu, IWebHostEnvironment environment)
    {
        _profileMenu = profileMenu;
        _environment = environment;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<ProfileDto>), 200)]
    public async Task<IActionResult> Get()
    {
        var data = await _profileMenu.GetProfileAsync(UserId);
        return Ok(ApiResponse<ProfileDto>.Ok(data));
    }

    [HttpPut]
    [ProducesResponseType(typeof(ApiResponse<ProfileDto>), 200)]
    public async Task<IActionResult> Update([FromBody] UpdateProfileRequest request)
    {
        var data = await _profileMenu.UpdateProfileAsync(UserId, request);
        return Ok(ApiResponse<ProfileDto>.Ok(data, "Profile updated."));
    }

    [HttpPost("avatar")]
    [RequestSizeLimit(MaxAvatarBytes)]
    [RequestFormLimits(MultipartBodyLengthLimit = MaxAvatarBytes)]
    [ProducesResponseType(typeof(ApiResponse<AvatarUploadDto>), 200)]
    public async Task<IActionResult> UploadAvatar([FromForm] IFormFile? avatar)
    {
        var file = avatar ?? Request.Form.Files.GetFile("file");
        if (file is null || file.Length == 0)
        {
            return BadRequest(ApiResponse<AvatarUploadDto>.Fail("Please choose an image file."));
        }

        if (file.Length > MaxAvatarBytes)
        {
            return BadRequest(ApiResponse<AvatarUploadDto>.Fail("Profile image must be 5 MB or smaller."));
        }

        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension) || !AllowedAvatarExtensions.Contains(extension))
        {
            return BadRequest(ApiResponse<AvatarUploadDto>.Fail("Only JPG, JPEG, PNG, and WEBP images are allowed."));
        }

        if (!AllowedAvatarContentTypes.Contains(file.ContentType))
        {
            return BadRequest(ApiResponse<AvatarUploadDto>.Fail("Only image files are allowed."));
        }

        var webRoot = string.IsNullOrWhiteSpace(_environment.WebRootPath)
            ? Path.Combine(_environment.ContentRootPath, "wwwroot")
            : _environment.WebRootPath;

        var avatarDirectory = Path.Combine(webRoot, "uploads", "avatars");
        Directory.CreateDirectory(avatarDirectory);

        var safeUserId = new string(UserId.Select(c => char.IsLetterOrDigit(c) ? c : '-').ToArray());
        var fileName = $"user-{safeUserId}-{DateTime.UtcNow:yyyyMMddHHmmss}-{Guid.NewGuid():N}{extension.ToLowerInvariant()}";
        var filePath = Path.Combine(avatarDirectory, fileName);

        await using (var stream = System.IO.File.Create(filePath))
        {
            await file.CopyToAsync(stream);
        }

        var avatarUrl = $"/uploads/avatars/{fileName}";
        var data = await _profileMenu.UpdateAvatarAsync(UserId, avatarUrl);
        return Ok(ApiResponse<AvatarUploadDto>.Ok(data, "Profile image updated successfully."));
    }
}
