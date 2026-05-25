using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class FamilyMember
{
    public int FamilyMemberId { get; set; }

    public string UserId { get; set; } = string.Empty;
    public ApplicationUser User { get; set; } = null!;

    // One Family → One Patient (linked at account creation, immutable thereafter)
    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public string PhoneNumber { get; set; } = string.Empty;
    public RelationshipType Relationship { get; set; }
}
