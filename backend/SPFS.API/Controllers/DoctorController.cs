using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// Doctor-only endpoints: list assigned patients, view a patient profile,
/// set the patient's condition level (Stable / Medium / Critical).
/// </summary>
[ApiController]
[Route("api/doctor")]
[Authorize(Roles = RoleNames.Doctor)]
public class DoctorController : ControllerBase
{
    private readonly IDoctorService _doctor;

    public DoctorController(IDoctorService doctor)
    {
        _doctor = doctor;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("profile")]
    [ProducesResponseType(typeof(ApiResponse<DoctorProfileDto>), 200)]
    public async Task<IActionResult> GetMyProfile()
    {
        var data = await _doctor.GetMyProfileAsync(UserId);
        return Ok(ApiResponse<DoctorProfileDto>.Ok(data));
    }

    [HttpGet("patients")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<DoctorPatientSummaryDto>>), 200)]
    public async Task<IActionResult> GetMyPatients()
    {
        var data = await _doctor.GetMyPatientsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<DoctorPatientSummaryDto>>.Ok(data));
    }

    [HttpGet("patients/{patientId:int}")]
    [ProducesResponseType(typeof(ApiResponse<DoctorPatientSummaryDto>), 200)]
    public async Task<IActionResult> GetPatient(int patientId)
    {
        var data = await _doctor.GetPatientAsync(UserId, patientId);
        return Ok(ApiResponse<DoctorPatientSummaryDto>.Ok(data));
    }

    /// <summary>Assigns the diagnosis / condition level. Triggers re-scheduling of the follow-up cadence.</summary>
    [HttpPost("patients/condition")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> SetCondition([FromBody] SetConditionLevelCommand command)
    {
        await _doctor.SetConditionLevelAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { }, "Condition level updated."));
    }
}
