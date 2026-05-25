using SPFS.Domain.Entities;

namespace SPFS.Application.Interfaces;

public interface IJwtService
{
    /// <summary>
    /// Generates a signed JWT containing userId, email, role and (for family) linkedPatientId.
    /// </summary>
    (string Token, DateTime ExpiresAt) GenerateToken(
        ApplicationUser user,
        string role,
        int? linkedPatientId = null);
}
