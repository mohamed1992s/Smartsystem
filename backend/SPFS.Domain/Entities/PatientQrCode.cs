namespace SPFS.Domain.Entities;

/// <summary>
/// A signed, opaque token that identifies a patient when a doctor scans a
/// QR code. The token itself is stored hashed (HMAC-SHA256 of the random
/// secret + patientId) so even a database leak does not yield a usable
/// scan code. The QR image only encodes:
///
///     spfs://patient?pid={patientId}&t={token}
///
/// — never raw medical data. The backend endpoint
/// <c>POST /api/patientsqr/scan</c> validates the token and returns the
/// patient summary.
/// </summary>
public class PatientQrCode
{
    public int PatientQrCodeId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    /// <summary>HMAC of (secret + patientId + nonce). Never the raw token.</summary>
    public string TokenHash { get; set; } = string.Empty;

    /// <summary>Random nonce mixed into the hash; safe to keep in plaintext.</summary>
    public string Nonce { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>Optional expiry. Null = never expires (rotated by issuing a new one).</summary>
    public DateTime? ExpiresAt { get; set; }

    public bool Revoked { get; set; }
    public DateTime? RevokedAt { get; set; }
}
