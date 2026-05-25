using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// Risk alerts feed for doctors + dashboard.
///
///   GET    /api/alerts/mine                  open alerts assigned to me
///   GET    /api/alerts/patient/{id}          full alert history for one patient
///   POST   /api/alerts/{id}/acknowledge      mark as seen
///   POST   /api/alerts/{id}/resolve          close with optional notes
///   GET    /api/alerts/dashboard             doctor dashboard rows (sorted Critical→Stable)
/// </summary>
[ApiController]
[Route("api/alerts")]
[Authorize]
public class AlertsController : ControllerBase
{
    private readonly IRiskAlertService _svc;
    public AlertsController(IRiskAlertService svc) => _svc = svc;

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("mine")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Mine([FromQuery] bool onlyOpen = true)
    {
        var rows = await _svc.GetForDoctorAsync(UserId, onlyOpen);
        return Ok(ApiResponse<IReadOnlyList<RiskAlertDto>>.Ok(rows));
    }

    [HttpGet("patient/{patientId:int}")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> ForPatient(int patientId)
    {
        var rows = await _svc.GetForPatientAsync(patientId);
        return Ok(ApiResponse<IReadOnlyList<RiskAlertDto>>.Ok(rows));
    }

    [HttpPost("{alertId:long}/acknowledge")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Acknowledge(long alertId)
    {
        await _svc.AcknowledgeAsync(UserId, alertId);
        return Ok(ApiResponse<object>.Ok(new { }, "Alert acknowledged."));
    }

    [HttpPost("{alertId:long}/resolve")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Resolve(long alertId, [FromBody] ResolveAlertCommand cmd)
    {
        await _svc.ResolveAsync(UserId, alertId, cmd ?? new ResolveAlertCommand());
        return Ok(ApiResponse<object>.Ok(new { }, "Alert resolved."));
    }

    [HttpGet("dashboard")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Dashboard()
    {
        var rows = await _svc.GetDashboardAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<DoctorDashboardPatientDto>>.Ok(rows));
    }
}
