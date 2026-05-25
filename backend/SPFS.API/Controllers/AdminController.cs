using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Admin;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// All account-creation endpoints live here, gated to ServiceManagement.
/// Self-registration is not permitted by design.
/// </summary>
[ApiController]
[Route("api/auth")]
[Authorize(Roles = RoleNames.ServiceManagement)]
public class AdminController : ControllerBase
{
    private readonly IAdminService _admin;

    public AdminController(IAdminService admin)
    {
        _admin = admin;
    }

    [HttpPost("create-doctor")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> CreateDoctor([FromBody] CreateDoctorDto dto)
    {
        var id = await _admin.CreateDoctorAsync(dto);
        return Ok(ApiResponse<object>.Ok(new { doctorId = id }, "Doctor account created."));
    }

    [HttpPost("create-patient")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> CreatePatient([FromBody] CreatePatientDto dto)
    {
        var id = await _admin.CreatePatientAsync(dto);
        return Ok(ApiResponse<object>.Ok(new { patientId = id }, "Patient account created."));
    }

    [HttpPost("create-family-member")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> CreateFamilyMember([FromBody] CreateFamilyMemberDto dto)
    {
        var id = await _admin.CreateFamilyMemberAsync(dto);
        return Ok(ApiResponse<object>.Ok(new { familyMemberId = id }, "Family member account created."));
    }
}
