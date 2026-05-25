using Microsoft.AspNetCore.Identity;

namespace SPFS.Domain.Entities;

/// <summary>
/// Custom Identity user. Acts as the root account for every role.
/// Role-specific data lives in <see cref="Doctor"/>, <see cref="Patient"/>
/// or <see cref="FamilyMember"/> profiles linked via UserId.
/// </summary>
public class ApplicationUser : IdentityUser
{
    public string FullName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // One-to-one navigations (only one will be populated per user)
    public Doctor? Doctor { get; set; }
    public Patient? Patient { get; set; }
    public FamilyMember? FamilyMember { get; set; }
}
