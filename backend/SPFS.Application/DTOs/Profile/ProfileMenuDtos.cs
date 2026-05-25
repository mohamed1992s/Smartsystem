using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Profile;

public class ProfileDto
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? Avatar { get; set; }
    public string? AvatarUrl { get; set; }
    public string? Specialty { get; set; }
    public string? Gender { get; set; }
    public int? Age { get; set; }
    public string? Address { get; set; }
}

public class AvatarUploadDto
{
    public string AvatarUrl { get; set; } = string.Empty;
    public string Avatar { get; set; } = string.Empty;
}

public class UpdateProfileRequest
{
    [MaxLength(200)]
    public string? Name { get; set; }

    [MaxLength(30)]
    public string? Phone { get; set; }
}

public class PaymentMethodDto
{
    public int Id { get; set; }
    public string CardHolderName { get; set; } = string.Empty;
    public string CardBrand { get; set; } = string.Empty;
    public string Last4 { get; set; } = string.Empty;
    public int ExpiryMonth { get; set; }
    public int ExpiryYear { get; set; }
    public bool IsDefault { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreatePaymentMethodRequest
{
    [Required, MaxLength(200)]
    public string CardHolderName { get; set; } = string.Empty;

    [Required, MaxLength(50)]
    public string CardBrand { get; set; } = string.Empty;

    [Required, RegularExpression(@"^\d{4}$")]
    public string Last4 { get; set; } = string.Empty;

    [Range(1, 12)]
    public int ExpiryMonth { get; set; }

    [Range(2000, 2100)]
    public int ExpiryYear { get; set; }

    public bool IsDefault { get; set; }
}

public class SupportTicketDto
{
    public int Id { get; set; }
    public string Subject { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public SupportTicketStatus Status { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}

public class CreateSupportTicketRequest
{
    [Required, MaxLength(200)]
    public string Subject { get; set; } = string.Empty;

    [Required, MaxLength(4000)]
    public string Message { get; set; } = string.Empty;
}
