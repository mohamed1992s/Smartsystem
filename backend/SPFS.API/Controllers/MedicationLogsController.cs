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
/// Medication adherence: patient marks dose Taken/Skipped/Delayed.
/// Doctors read summaries from the dashboard.
///
///   POST  /api/medicationlogs/mark
///   GET   /api/medicationlogs/today
///   GET   /api/medicationlogs/history
///   GET   /api/medicationlogs/summary
///   GET   /api/medicationlogs/patient/{id}/summary    (doctor)
/// </summary>
[ApiController]
[Route("api/medicationlogs")]
[Authorize]
public class MedicationLogsController : ControllerBase
{
    private readonly IMedicationLogService _svc;
    private readonly AppDbContext _db;

    public MedicationLogsController(IMedicationLogService svc, AppDbContext db)
    {
        _svc = svc;
        _db = db;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpPost("mark")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Mark([FromBody] MarkMedicationCommand cmd)
    {
        var pid = await ResolvePatientIdAsync();
        var dto = await _svc.MarkAsync(pid, cmd);
        return Ok(ApiResponse<MedicationLogDto>.Ok(dto, "Recorded."));
    }

    [HttpGet("today")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Today()
    {
        var pid = await ResolvePatientIdAsync();
        var rows = await _svc.GetTodayForPatientAsync(pid);
        return Ok(ApiResponse<IReadOnlyList<MedicationLogDto>>.Ok(rows));
    }

    [HttpGet("history")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> History([FromQuery] int take = 100)
    {
        var pid = await ResolvePatientIdAsync();
        var rows = await _svc.GetHistoryAsync(pid, take);
        return Ok(ApiResponse<IReadOnlyList<MedicationLogDto>>.Ok(rows));
    }

    [HttpGet("summary")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Summary([FromQuery] int days = 7)
    {
        var pid = await ResolvePatientIdAsync();
        var s = await _svc.GetSummaryAsync(pid, days);
        return Ok(ApiResponse<MedicationAdherenceSummaryDto>.Ok(s));
    }

    [HttpGet("patient/{patientId:int}/summary")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> SummaryFor(int patientId, [FromQuery] int days = 7)
    {
        var s = await _svc.GetSummaryAsync(patientId, days);
        return Ok(ApiResponse<MedicationAdherenceSummaryDto>.Ok(s));
    }

    [HttpGet("patient/{patientId:int}/today")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> TodayFor(int patientId)
    {
        var rows = await _svc.GetTodayForPatientAsync(patientId);
        return Ok(ApiResponse<IReadOnlyList<MedicationLogDto>>.Ok(rows));
    }

    private async Task<int> ResolvePatientIdAsync()
    {
        var p = await _db.Patients.FirstOrDefaultAsync(x => x.UserId == UserId)
            ?? throw new ForbiddenException("No patient profile.");
        return p.PatientId;
    }
}
