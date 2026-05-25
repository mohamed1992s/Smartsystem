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
/// Bundle endpoint the Flutter app calls to (re)build local notification
/// schedules. There is NO Firebase / no remote push — the device alarms
/// itself.
///
///   GET /api/schedules/me                       Patient's own schedule
///   GET /api/schedules/patient/{patientId}      Same, doctor-readable
/// </summary>
[ApiController]
[Route("api/schedules")]
[Authorize]
public class SchedulesController : ControllerBase
{
    private readonly IScheduleSyncService _svc;
    private readonly AppDbContext _db;

    public SchedulesController(IScheduleSyncService svc, AppDbContext db)
    {
        _svc = svc;
        _db = db;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("me")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Me([FromQuery] int days = 7)
    {
        var p = await _db.Patients.FirstOrDefaultAsync(x => x.UserId == UserId)
            ?? throw new ForbiddenException("No patient profile.");
        var dto = await _svc.GetForPatientAsync(p.PatientId, days);
        return Ok(ApiResponse<PatientScheduleSyncDto>.Ok(dto));
    }

    [HttpGet("patient/{patientId:int}")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement + "," + RoleNames.Patient)]
    public async Task<IActionResult> ForPatient(int patientId, [FromQuery] int days = 7)
    {
        var dto = await _svc.GetForPatientAsync(patientId, days);
        return Ok(ApiResponse<PatientScheduleSyncDto>.Ok(dto));
    }
}
