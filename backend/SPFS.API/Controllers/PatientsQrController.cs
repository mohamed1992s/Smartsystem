using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.API.Controllers;

/// <summary>
/// Patient QR code: secure, signed, opaque token.
///
///   GET    /api/patientsqr/me            patient gets / rotates own QR
///   POST   /api/patientsqr/scan          doctor decodes + verifies a payload
///   POST   /api/patientsqr/{pid}/revoke  service-management revokes a token
/// </summary>
[ApiController]
[Route("api/patientsqr")]
[Authorize]
public class PatientsQrController : ControllerBase
{
    private readonly IPatientQrService _svc;
    private readonly AppDbContext _db;

    public PatientsQrController(IPatientQrService svc, AppDbContext db)
    {
        _svc = svc;
        _db = db;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("me")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Mine()
    {
        var p = await _db.Patients.FirstOrDefaultAsync(x => x.UserId == UserId)
            ?? throw new ForbiddenException("No patient profile.");
        var dto = await _svc.IssueAsync(p.PatientId);
        return Ok(ApiResponse<PatientQrDto>.Ok(dto));
    }

    [HttpPost("scan")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Scan([FromBody] ScanQrCommand cmd)
    {
        var dto = await _svc.ScanAsync(cmd);
        return Ok(ApiResponse<ScannedPatientDto>.Ok(dto));
    }

    [HttpPost("{patientId:int}/revoke")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    public async Task<IActionResult> Revoke(int patientId)
    {
        await _svc.RevokeAsync(patientId);
        return Ok(ApiResponse<object>.Ok(new { }, "QR revoked."));
    }
}
