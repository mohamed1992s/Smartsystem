using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.FollowUpModule;

/// <summary>
/// Issues + verifies HMAC-signed QR tokens. The DB only stores the SHA-256
/// of (Secret + PatientId + Nonce + RawToken); the raw token never lives
/// in the database, so a leak does not yield a valid scan code.
/// </summary>
public class PatientQrService : IPatientQrService
{
    private readonly AppDbContext _db;
    private readonly string _serverSecret;

    public PatientQrService(AppDbContext db, IConfiguration cfg)
    {
        _db = db;
        // Re-uses the JWT secret as a server-side HMAC key (not exposed to clients).
        _serverSecret = cfg["Jwt:Secret"] ?? "spfs-dev-fallback-secret-change-me";
    }

    private static string Base64Url(byte[] bytes) =>
        Convert.ToBase64String(bytes)
            .Replace('+', '-').Replace('/', '_').TrimEnd('=');

    private string Hash(int patientId, string nonce, string rawToken)
    {
        using var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(_serverSecret));
        var input = Encoding.UTF8.GetBytes($"{patientId}|{nonce}|{rawToken}");
        return Base64Url(hmac.ComputeHash(input));
    }

    public async Task<PatientQrDto> IssueAsync(int patientId, CancellationToken ct = default)
    {
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.PatientId == patientId, ct)
            ?? throw new NotFoundException("Patient not found.");

        // Revoke previous tokens
        var prev = await _db.Set<PatientQrCode>()
            .Where(q => q.PatientId == patientId && !q.Revoked)
            .ToListAsync(ct);
        foreach (var p in prev)
        {
            p.Revoked = true;
            p.RevokedAt = DateTime.UtcNow;
        }

        // Random raw token (only the QR image carries it)
        var rng = RandomNumberGenerator.GetBytes(24);
        var rawToken = Base64Url(rng);
        var nonce = Base64Url(RandomNumberGenerator.GetBytes(8));
        var hash = Hash(patientId, nonce, rawToken);

        var row = new PatientQrCode
        {
            PatientId = patientId,
            Nonce = nonce,
            TokenHash = hash,
            CreatedAt = DateTime.UtcNow,
            ExpiresAt = null
        };
        _db.Add(row);
        await _db.SaveChangesAsync(ct);

        var payload = $"spfs://patient?pid={patientId}&n={nonce}&t={rawToken}";
        return new PatientQrDto
        {
            PatientId = patientId,
            QrPayload = payload,
            IssuedAt = row.CreatedAt,
            ExpiresAt = row.ExpiresAt
        };
    }

    public async Task<PatientQrDto> GetCurrentAsync(int patientId, CancellationToken ct = default)
    {
        var row = await _db.Set<PatientQrCode>()
            .Where(q => q.PatientId == patientId && !q.Revoked)
            .OrderByDescending(q => q.CreatedAt)
            .FirstOrDefaultAsync(ct);

        if (row == null)
            return await IssueAsync(patientId, ct);

        // We can't recover the raw token (only its hash is stored). The client
        // already has the latest copy; if it lost it, just rotate.
        return await IssueAsync(patientId, ct);
    }

    public async Task RevokeAsync(int patientId, CancellationToken ct = default)
    {
        var rows = await _db.Set<PatientQrCode>()
            .Where(q => q.PatientId == patientId && !q.Revoked)
            .ToListAsync(ct);
        foreach (var r in rows) { r.Revoked = true; r.RevokedAt = DateTime.UtcNow; }
        await _db.SaveChangesAsync(ct);
    }

    public async Task<ScannedPatientDto> ScanAsync(ScanQrCommand cmd, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(cmd.QrPayload))
            throw new AppException("Empty QR payload.");

        // Parse spfs://patient?pid=...&n=...&t=...
        if (!Uri.TryCreate(cmd.QrPayload, UriKind.Absolute, out var uri) ||
            !string.Equals(uri.Scheme, "spfs", StringComparison.OrdinalIgnoreCase))
            throw new AppException("Invalid QR code.");

        var qs = System.Web.HttpUtility.ParseQueryString(uri.Query);
        if (!int.TryParse(qs["pid"], out var pid))
            throw new AppException("Invalid QR code.");
        var nonce = qs["n"] ?? "";
        var token = qs["t"] ?? "";
        if (string.IsNullOrWhiteSpace(nonce) || string.IsNullOrWhiteSpace(token))
            throw new AppException("Invalid QR code.");

        var expectedHash = Hash(pid, nonce, token);
        var row = await _db.Set<PatientQrCode>()
            .FirstOrDefaultAsync(q => q.PatientId == pid && q.Nonce == nonce && !q.Revoked, ct)
            ?? throw new ForbiddenException("QR token not recognised.");

        if (!CryptographicOperations.FixedTimeEquals(
                Encoding.UTF8.GetBytes(row.TokenHash),
                Encoding.UTF8.GetBytes(expectedHash)))
            throw new ForbiddenException("QR token failed verification.");

        if (row.ExpiresAt.HasValue && row.ExpiresAt < DateTime.UtcNow)
            throw new ForbiddenException("QR token expired.");

        var p = await _db.Patients
            .Include(x => x.User)
            .FirstOrDefaultAsync(x => x.PatientId == pid, ct)
            ?? throw new NotFoundException("Patient not found.");

        var lastResp = await _db.Set<FollowUpResponse>()
            .Where(r => r.PatientId == pid)
            .OrderByDescending(r => r.CreatedAt)
            .FirstOrDefaultAsync(ct);

        var openAlerts = await _db.Set<RiskAlert>()
            .CountAsync(a => a.PatientId == pid && !a.Resolved, ct);

        var hasPlan = await _db.Set<FollowUpPlan>()
            .AnyAsync(x => x.PatientId == pid && x.Status == FollowUpPlanStatus.Active, ct);

        return new ScannedPatientDto
        {
            PatientId = p.PatientId,
            FullName = p.User.FullName,
            Gender = p.Gender,
            DateOfBirth = p.DateOfBirth,
            PhoneNumber = p.PhoneNumber,
            Diagnosis = p.Diagnosis,
            ConditionLevel = p.ConditionLevel,
            LatestRiskLevel = lastResp?.RiskLevel,
            LastCheckInAt = lastResp?.CreatedAt,
            OpenAlerts = openAlerts,
            HasActivePlan = hasPlan
        };
    }
}
