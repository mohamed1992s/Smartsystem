using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Emergency;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.API.Hubs;

[Authorize]
public class EmergencyHub : Hub
{
    private static readonly string[] StaffGroups =
    {
        EmergencyHubGroups.Doctors,
        EmergencyHubGroups.RapidResponseTeam
    };

    private readonly IEmergencyService _emergencyService;
    private readonly AppDbContext _db;

    public EmergencyHub(IEmergencyService emergencyService, AppDbContext db)
    {
        _emergencyService = emergencyService;
        _db = db;
    }

    public override async Task OnConnectedAsync()
    {
        var user = Context.User ?? throw new UnauthorizedException();
        var userId = UserId;

        if (user.IsInRole(RoleNames.Doctor))
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, EmergencyHubGroups.Doctors);
        }

        if (user.IsInRole(RoleNames.ServiceManagement))
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, EmergencyHubGroups.RapidResponseTeam);
        }

        if (user.IsInRole(RoleNames.Patient))
        {
            var patientId = await _db.Patients
                .Where(p => p.UserId == userId)
                .Select(p => (int?)p.PatientId)
                .FirstOrDefaultAsync(Context.ConnectionAborted);

            if (patientId.HasValue)
            {
                await Groups.AddToGroupAsync(
                    Context.ConnectionId,
                    EmergencyHubGroups.Patient(patientId.Value));
            }
        }

        await base.OnConnectedAsync();
    }

    [Authorize(Roles = RoleNames.Patient)]
    public async Task<EmergencyDto> TriggerEmergency(TriggerEmergencyCommand command)
    {
        var emergency = await _emergencyService.TriggerAsync(
            UserId,
            command,
            Context.ConnectionAborted);

        await Clients.Groups(StaffGroups).SendAsync(
            EmergencyHubEvents.ReceiveEmergencyAlert,
            emergency,
            Context.ConnectionAborted);

        return emergency;
    }

    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<EmergencyDto> AcknowledgeEmergency(Guid emergencyId)
    {
        var emergency = await _emergencyService.AcknowledgeAsync(
            UserId,
            emergencyId,
            Context.ConnectionAborted);

        await BroadcastStatusAsync(emergency);
        return emergency;
    }

    [Authorize(Roles = RoleNames.Doctor + "," + RoleNames.ServiceManagement)]
    public async Task<EmergencyDto> ResolveEmergency(
        Guid emergencyId,
        ResolveEmergencyCommand command)
    {
        var emergency = await _emergencyService.ResolveAsync(
            UserId,
            emergencyId,
            command,
            Context.ConnectionAborted);

        await BroadcastStatusAsync(emergency);
        return emergency;
    }

    private string UserId =>
        Context.User?.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? throw new UnauthorizedException();

    private async Task BroadcastStatusAsync(EmergencyDto emergency)
    {
        await Clients.Groups(StaffGroups).SendAsync(
            EmergencyHubEvents.EmergencyStatusChanged,
            emergency,
            Context.ConnectionAborted);

        await Clients.Group(EmergencyHubGroups.Patient(emergency.PatientId)).SendAsync(
            EmergencyHubEvents.EmergencyStatusChanged,
            emergency,
            Context.ConnectionAborted);
    }
}
