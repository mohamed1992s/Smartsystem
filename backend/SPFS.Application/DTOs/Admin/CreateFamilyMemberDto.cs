using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Admin;

public class CreateFamilyMemberDto
{
    [Required] public string FullName { get; set; } = string.Empty;
    [Required, EmailAddress] public string Email { get; set; } = string.Empty;
    [Required, MinLength(6)] public string Password { get; set; } = string.Empty;
    [Required, Phone] public string PhoneNumber { get; set; } = string.Empty;
    [Required] public RelationshipType Relationship { get; set; }

    /// <summary>The patient this family account is bound to. Required at creation time.</summary>
    [Required] public int LinkedPatientId { get; set; }
}
