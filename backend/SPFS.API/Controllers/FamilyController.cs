using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Family;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// Family-only endpoints. A family account can read the patient profile they
/// were linked to at creation, view prescriptions/appointments, and submit
/// a health-status response on the patient's behalf.
/// </summary>
[ApiController]
[Route("api/family")]
[Authorize(Roles = RoleNames.Family)]
public class FamilyController : ControllerBase
{
    private readonly IFamilyService _family;

    public FamilyController(IFamilyService family)
    {
        _family = family;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("patient")]
    [ProducesResponseType(typeof(ApiResponse<FamilyPatientViewDto>), 200)]
    public async Task<IActionResult> GetPatient()
    {
        var data = await _family.GetLinkedPatientAsync(UserId);
        return Ok(ApiResponse<FamilyPatientViewDto>.Ok(data));
    }

    [HttpGet("prescriptions")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PrescriptionDto>>), 200)]
    public async Task<IActionResult> GetPrescriptions()
    {
        var data = await _family.GetLinkedPatientPrescriptionsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<PrescriptionDto>>.Ok(data));
    }

    [HttpGet("appointments")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AppointmentDto>>), 200)]
    public async Task<IActionResult> GetAppointments()
    {
        var data = await _family.GetLinkedPatientAppointmentsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<AppointmentDto>>.Ok(data));
    }

    [HttpGet("responses")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PatientResponseHistoryDto>>), 200)]
    public async Task<IActionResult> GetResponses([FromQuery] int take = 100)
    {
        var data = await _family.GetLinkedPatientResponsesAsync(UserId, take);
        return Ok(ApiResponse<IReadOnlyList<PatientResponseHistoryDto>>.Ok(data));
    }

    /// <summary>Family submits a health-status response on behalf of the linked patient.</summary>
    [HttpPost("response")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> SubmitResponse([FromBody] SubmitPatientResponseCommand command)
    {
        await _family.SubmitPatientStatusAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { }, "Response recorded on behalf of the patient."));
    }
}
