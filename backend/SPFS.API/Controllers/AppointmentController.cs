using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/appointments")]
[Authorize]
public class AppointmentController : ControllerBase
{
    private readonly IAppointmentService _appointments;

    public AppointmentController(IAppointmentService appointments)
    {
        _appointments = appointments;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    /// <summary>Doctor creates an appointment for one of their patients.</summary>
    [HttpPost]
    [Authorize(Roles = RoleNames.Doctor)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> Create([FromBody] CreateAppointmentCommand command)
    {
        var id = await _appointments.CreateAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { appointmentId = id }, "Appointment scheduled."));
    }

    /// <summary>Doctor: list every appointment they own.</summary>
    [HttpGet("mine/doctor")]
    [Authorize(Roles = RoleNames.Doctor)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AppointmentDto>>), 200)]
    public async Task<IActionResult> MyAsDoctor()
    {
        var data = await _appointments.GetForDoctorAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<AppointmentDto>>.Ok(data));
    }

    /// <summary>Patient: list their own appointments.</summary>
    [HttpGet("mine/patient")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AppointmentDto>>), 200)]
    public async Task<IActionResult> MyAsPatient()
    {
        var data = await _appointments.GetForPatientAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<AppointmentDto>>.Ok(data));
    }

    /// <summary>Doctor / Family: read appointments for a specific patient.</summary>
    [HttpGet("by-patient/{patientId:int}")]
    [Authorize(Roles = $"{RoleNames.Doctor},{RoleNames.Family}")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AppointmentDto>>), 200)]
    public async Task<IActionResult> ByPatient(int patientId)
    {
        var data = await _appointments.GetForPatientByIdAsync(UserId, patientId);
        return Ok(ApiResponse<IReadOnlyList<AppointmentDto>>.Ok(data));
    }
}
