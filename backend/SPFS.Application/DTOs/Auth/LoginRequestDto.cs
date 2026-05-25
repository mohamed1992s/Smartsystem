using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Auth;

public class LoginRequestDto
{
    [Required, EmailAddress]
    public string Email { get; set; } = string.Empty;

    [Required, MinLength(6)]
    public string Password { get; set; } = string.Empty;

    /// <summary>
    /// The portal the user is trying to access. The server validates that the
    /// authenticated account actually belongs to this role.
    /// </summary>
    [Required]
    public UserRole Role { get; set; }
}
