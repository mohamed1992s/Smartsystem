using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/doctors")]
[Authorize(Roles = RoleNames.Patient + "," + RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
public class DoctorsController : ControllerBase
{
    private readonly IDoctorDirectoryService _doctorDirectory;

    public DoctorsController(IDoctorDirectoryService doctorDirectory)
    {
        _doctorDirectory = doctorDirectory;
    }

    [HttpGet("specialties")]
    [ProducesResponseType(typeof(DoctorSpecialtiesResponseDto), 200)]
    public async Task<IActionResult> GetSpecialties(CancellationToken cancellationToken)
    {
        var data = await _doctorDirectory.GetSpecialtiesAsync(cancellationToken);
        return Ok(data);
    }

    [HttpGet]
    [ProducesResponseType(typeof(DoctorsResponseDto), 200)]
    public async Task<IActionResult> GetDoctors(
        [FromQuery] string? specialty = null,
        CancellationToken cancellationToken = default)
    {
        var data = await _doctorDirectory.GetDoctorsAsync(specialty, cancellationToken);
        return Ok(data);
    }
}
