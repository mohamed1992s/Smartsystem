namespace SPFS.Domain.Enums;

/// <summary>
/// The four roles supported by the Smart Patient Follow-up System.
/// Stored as strings in AspNetRoles. Use the <see cref="Names"/> constants
/// when applying [Authorize(Roles = "...")].
/// </summary>
public enum UserRole
{
    ServiceManagement = 1,
    Doctor = 2,
    Patient = 3,
    Family = 4
}

public static class RoleNames
{
    public const string ServiceManagement = nameof(UserRole.ServiceManagement);
    public const string Doctor = nameof(UserRole.Doctor);
    public const string Patient = nameof(UserRole.Patient);
    public const string Family = nameof(UserRole.Family);

    public static readonly string[] All =
    {
        ServiceManagement, Doctor, Patient, Family
    };
}
