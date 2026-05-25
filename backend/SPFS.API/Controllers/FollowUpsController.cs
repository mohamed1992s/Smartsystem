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
/// Endpoints for the Post-Discharge Follow-up Plan & Response feature.
///
///   Doctor:
///     POST   /api/followups                       create plan
///     PATCH  /api/followups/{id}                  update plan
///     POST   /api/followups/{id}/pause|resume|end pause/resume/end
///     GET    /api/followups/mine                  list my plans
///
///   Patient:
///     GET    /api/followups/active                my active plan
///     POST   /api/followups/responses             submit a response
///     GET    /api/followups/responses             my response history
///
///   Family:
///     POST   /api/followups/responses/by-family   submit on behalf of patient
/// </summary>
[ApiController]
[Route("api/followups")]
[Authorize]
public class FollowUpsController : ControllerBase
{
    private readonly IFollowUpPlanService _svc;
    private readonly AppDbContext _db;

    public FollowUpsController(IFollowUpPlanService svc, AppDbContext db)
    {
        _svc = svc;
        _db = db;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    // ─────────── Doctor ───────────

    [HttpPost]
    [Authorize(Roles = RoleNames.Doctor)]
    [ProducesResponseType(typeof(ApiResponse<FollowUpPlanDto>), 200)]
    public async Task<IActionResult> Create([FromBody] CreateFollowUpPlanCommand cmd)
    {
        var dto = await _svc.CreatePlanAsync(UserId, cmd);
        return Ok(ApiResponse<FollowUpPlanDto>.Ok(dto, "Follow-up plan created."));
    }

    [HttpPatch("{planId:int}")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Update(int planId, [FromBody] UpdateFollowUpPlanCommand cmd)
    {
        var dto = await _svc.UpdatePlanAsync(UserId, planId, cmd);
        return Ok(ApiResponse<FollowUpPlanDto>.Ok(dto, "Plan updated."));
    }

    [HttpPost("{planId:int}/pause")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Pause(int planId)
    {
        await _svc.PausePlanAsync(UserId, planId);
        return Ok(ApiResponse<object>.Ok(new { }, "Plan paused."));
    }

    [HttpPost("{planId:int}/resume")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Resume(int planId)
    {
        await _svc.ResumePlanAsync(UserId, planId);
        return Ok(ApiResponse<object>.Ok(new { }, "Plan resumed."));
    }

    [HttpPost("{planId:int}/end")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> End(int planId)
    {
        await _svc.EndPlanAsync(UserId, planId);
        return Ok(ApiResponse<object>.Ok(new { }, "Plan ended."));
    }

    [HttpGet("mine")]
    [Authorize(Roles = RoleNames.Doctor)]
    public async Task<IActionResult> Mine()
    {
        var rows = await _svc.GetPlansForDoctorAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<FollowUpPlanDto>>.Ok(rows));
    }

    [HttpGet("patient/{patientId:int}/active")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> GetActiveFor(int patientId)
    {
        var dto = await _svc.GetActivePlanForPatientAsync(patientId);
        return Ok(ApiResponse<FollowUpPlanDto?>.Ok(dto));
    }

    // ─────────── Patient ───────────

    [HttpGet("active")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> ActiveForMe()
    {
        var pid = await ResolvePatientIdAsync();
        var dto = await _svc.GetActivePlanForPatientAsync(pid);
        return Ok(ApiResponse<FollowUpPlanDto?>.Ok(dto));
    }

    [HttpPost("responses")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Submit([FromBody] SubmitFollowUpResponseCommand cmd)
    {
        var pid = await ResolvePatientIdAsync();
        var dto = await _svc.SubmitResponseAsync(pid, cmd, submittedByFamily: false);
        return Ok(ApiResponse<FollowUpResponseDto>.Ok(dto, "Response submitted."));
    }

    [HttpGet("responses")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> MyHistory([FromQuery] int take = 50)
    {
        var pid = await ResolvePatientIdAsync();
        var rows = await _svc.GetResponseHistoryAsync(pid, take);
        return Ok(ApiResponse<IReadOnlyList<FollowUpResponseDto>>.Ok(rows));
    }

    [HttpGet("patient/{patientId:int}/responses")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.Family + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> HistoryFor(int patientId, [FromQuery] int take = 50)
    {
        var rows = await _svc.GetResponseHistoryAsync(patientId, take);
        return Ok(ApiResponse<IReadOnlyList<FollowUpResponseDto>>.Ok(rows));
    }

    // ─────────── Family on-behalf-of ───────────

    [HttpPost("responses/by-family")]
    [Authorize(Roles = RoleNames.Family)]
    public async Task<IActionResult> SubmitByFamily([FromBody] SubmitFollowUpResponseCommand cmd)
    {
        // resolve which patient this family member is linked to
        var fam = await _db.FamilyMembers.FirstOrDefaultAsync(f => f.UserId == UserId)
            ?? throw new ForbiddenException("No family record.");
        var dto = await _svc.SubmitResponseAsync(fam.PatientId, cmd, submittedByFamily: true);
        return Ok(ApiResponse<FollowUpResponseDto>.Ok(dto, "Response submitted on behalf of patient."));
    }

    // ─────────── helpers ───────────

    private async Task<int> ResolvePatientIdAsync()
    {
        var p = await _db.Patients.FirstOrDefaultAsync(x => x.UserId == UserId)
            ?? throw new ForbiddenException("No patient profile.");
        return p.PatientId;
    }
}
