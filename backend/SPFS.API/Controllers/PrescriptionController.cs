using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// Digital prescription (Roshata) endpoints.
/// Only the Doctor can create. Doctor / Patient / linked Family can read.
/// </summary>
[ApiController]
[Route("api/prescriptions")]
[Authorize]
public class PrescriptionController : ControllerBase
{
    private readonly IPrescriptionService _prescriptions;

    public PrescriptionController(IPrescriptionService prescriptions)
    {
        _prescriptions = prescriptions;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    /// <summary>Doctor creates a prescription. The system extracts dose times automatically.</summary>
    [HttpPost]
    [Authorize(Roles = RoleNames.Doctor)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> Create([FromBody] CreatePrescriptionCommand command)
    {
        var id = await _prescriptions.CreateAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { prescriptionId = id }, "Prescription created."));
    }

    [HttpGet("{prescriptionId:int}")]
    [ProducesResponseType(typeof(ApiResponse<PrescriptionDto>), 200)]
    public async Task<IActionResult> GetById(int prescriptionId)
    {
        var dto = await _prescriptions.GetByIdAsync(UserId, prescriptionId);
        return Ok(ApiResponse<PrescriptionDto>.Ok(dto));
    }

    [HttpGet("by-patient/{patientId:int}")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PrescriptionDto>>), 200)]
    public async Task<IActionResult> ByPatient(int patientId)
    {
        var data = await _prescriptions.GetForPatientAsync(UserId, patientId);
        return Ok(ApiResponse<IReadOnlyList<PrescriptionDto>>.Ok(data));
    }

    /// <summary>Patient lists their own prescriptions.</summary>
    [HttpGet("mine")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PrescriptionDto>>), 200)]
    public async Task<IActionResult> Mine()
    {
        var data = await _prescriptions.GetMyPrescriptionsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<PrescriptionDto>>.Ok(data));
    }
}
