using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using SPFS.API.Hubs;
using SPFS.Application.DTOs.Emergency;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/emergencies")]
[Authorize]
public class EmergenciesController : ControllerBase
{
    private static readonly string[] StaffGroups =
    {
        EmergencyHubGroups.Doctors,
        EmergencyHubGroups.RapidResponseTeam
    };

    private readonly IEmergencyService _emergencies;
    private readonly IHubContext<EmergencyHub> _hub;

    public EmergenciesController(
        IEmergencyService emergencies,
        IHubContext<EmergencyHub> hub)
    {
        _emergencies = emergencies;
        _hub = hub;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("active")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> Active(CancellationToken ct)
    {
        var rows = await _emergencies.GetActiveForStaffAsync(UserId, ct);
        return Ok(ApiResponse<IReadOnlyList<EmergencyDto>>.Ok(rows));
    }

    [HttpGet("{emergencyId:guid}/logs")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> Logs(Guid emergencyId, CancellationToken ct)
    {
        var rows = await _emergencies.GetLogsAsync(emergencyId, ct);
        return Ok(ApiResponse<IReadOnlyList<EmergencyLogDto>>.Ok(rows));
    }

    [HttpPost("trigger")]
    [Authorize(Roles = RoleNames.Patient)]
    public async Task<IActionResult> Trigger([FromBody] TriggerEmergencyCommand command, CancellationToken ct)
    {
        var emergency = await _emergencies.TriggerAsync(UserId, command, ct);
        await _hub.Clients.Groups(StaffGroups).SendAsync(
            EmergencyHubEvents.ReceiveEmergencyAlert,
            emergency,
            ct);

        return Ok(ApiResponse<EmergencyDto>.Ok(emergency, "Emergency SOS triggered."));
    }

    [HttpPost("{emergencyId:guid}/acknowledge")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> Acknowledge(Guid emergencyId, CancellationToken ct)
    {
        var emergency = await _emergencies.AcknowledgeAsync(UserId, emergencyId, ct);
        await BroadcastStatusAsync(emergency, ct);
        return Ok(ApiResponse<EmergencyDto>.Ok(emergency, "Emergency acknowledged."));
    }

    [HttpPost("{emergencyId:guid}/resolve")]
    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<IActionResult> Resolve(
        Guid emergencyId,
        [FromBody] ResolveEmergencyCommand command,
        CancellationToken ct)
    {
        var emergency = await _emergencies.ResolveAsync(UserId, emergencyId, command, ct);
        await BroadcastStatusAsync(emergency, ct);
        return Ok(ApiResponse<EmergencyDto>.Ok(emergency, "Emergency resolved."));
    }

    private async Task BroadcastStatusAsync(EmergencyDto emergency, CancellationToken ct)
    {
        await _hub.Clients.Groups(StaffGroups).SendAsync(
            EmergencyHubEvents.EmergencyStatusChanged,
            emergency,
            ct);

        await _hub.Clients.Group(EmergencyHubGroups.Patient(emergency.PatientId)).SendAsync(
            EmergencyHubEvents.EmergencyStatusChanged,
            emergency,
            ct);
    }
}
