using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Emergency;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;
using EmergencyEntity = SPFS.Domain.Entities.Emergency;

namespace SPFS.Infrastructure.Services;

public class EmergencyService : IEmergencyService
{
    private readonly AppDbContext _db;
    private readonly INotificationSender _notifications;
    private readonly UserManager<ApplicationUser> _userManager;
    private readonly IFollowUpScheduler _scheduler;

    public EmergencyService(
        AppDbContext db,
        INotificationSender notifications,
        UserManager<ApplicationUser> userManager,
        IFollowUpScheduler scheduler)
    {
        _db = db;
        _notifications = notifications;
        _userManager = userManager;
        _scheduler = scheduler;
    }

    public async Task<EmergencyDto> TriggerAsync(
        string patientUserId,
        TriggerEmergencyCommand command,
        CancellationToken ct = default)
    {
        command ??= new TriggerEmergencyCommand();

        var patient = await _db.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == patientUserId, ct)
            ?? throw new ForbiddenException("Only patient accounts can trigger SOS.");

        return await CreateEmergencyAsync(
            patient.PatientId,
            NormalizeReason(command.Reason),
            command.TriageLevel,
            patientUserId,
            ct);
    }

    public async Task<IReadOnlyList<EmergencyDto>> GetActiveForStaffAsync(
        string userId,
        CancellationToken ct = default)
    {
        var isDoctor = await _db.Doctors.AnyAsync(d => d.UserId == userId, ct);
        var user = await _userManager.FindByIdAsync(userId);
        var isServiceManagement = user != null
            && await _userManager.IsInRoleAsync(user, RoleNames.ServiceManagement);

        if (!isDoctor && !isServiceManagement)
            throw new ForbiddenException("Only medical staff can view active emergencies.");

        var rows = await BaseEmergencyQuery()
            .Where(e => e.Status != EmergencyStatus.Resolved)
            .OrderBy(e => e.TriageLevel)
            .ThenBy(e => e.TriggeredAt)
            .Take(200)
            .ToListAsync(ct);

        return rows.Select(Map).ToList();
    }

    public async Task<EmergencyDto> AcknowledgeAsync(
        string staffUserId,
        Guid emergencyId,
        CancellationToken ct = default)
    {
        var emergency = await BaseEmergencyQuery()
            .FirstOrDefaultAsync(e => e.EmergencyId == emergencyId, ct)
            ?? throw new NotFoundException("Emergency not found.");

        if (emergency.Status == EmergencyStatus.Resolved)
            throw new AppException("This emergency has already been resolved.");

        var from = emergency.Status;
        var now = DateTime.UtcNow;
        var doctor = await _db.Doctors
            .Include(d => d.User)
            .FirstOrDefaultAsync(d => d.UserId == staffUserId, ct);

        emergency.Status = EmergencyStatus.Responding;
        emergency.RespondingAt ??= now;
        emergency.UpdatedAt = now;
        emergency.AcknowledgedByUserId ??= staffUserId;
        if (doctor != null)
        {
            emergency.AssignedDoctorId ??= doctor.DoctorId;
            emergency.AssignedDoctor ??= doctor;
        }

        _db.EmergencyLogs.Add(new EmergencyLog
        {
            EmergencyId = emergency.EmergencyId,
            Action = EmergencyLogAction.Acknowledged,
            FromStatus = from,
            ToStatus = emergency.Status,
            ActorUserId = staffUserId,
            Note = doctor == null ? "Acknowledged by response team." : "Doctor acknowledged SOS.",
            CreatedAt = now
        });

        await _db.SaveChangesAsync(ct);
        return Map(emergency);
    }

    public async Task<EmergencyDto> ResolveAsync(
        string staffUserId,
        Guid emergencyId,
        ResolveEmergencyCommand command,
        CancellationToken ct = default)
    {
        command ??= new ResolveEmergencyCommand();

        var emergency = await BaseEmergencyQuery()
            .FirstOrDefaultAsync(e => e.EmergencyId == emergencyId, ct)
            ?? throw new NotFoundException("Emergency not found.");

        if (emergency.Status == EmergencyStatus.Resolved)
            return Map(emergency);

        var from = emergency.Status;
        var now = DateTime.UtcNow;
        emergency.Status = EmergencyStatus.Resolved;
        emergency.ResolvedAt = now;
        emergency.UpdatedAt = now;
        emergency.ResolvedByUserId = staffUserId;
        emergency.ResolutionNotes = command.Notes;

        _db.EmergencyLogs.Add(new EmergencyLog
        {
            EmergencyId = emergency.EmergencyId,
            Action = EmergencyLogAction.Resolved,
            FromStatus = from,
            ToStatus = EmergencyStatus.Resolved,
            ActorUserId = staffUserId,
            Note = command.Notes,
            CreatedAt = now
        });

        var legacyAlert = await _db.EmergencyAlerts
            .Where(a => a.PatientId == emergency.PatientId && !a.Acknowledged)
            .OrderByDescending(a => a.RaisedAt)
            .FirstOrDefaultAsync(ct);
        if (legacyAlert != null)
        {
            legacyAlert.Acknowledged = true;
            legacyAlert.AcknowledgedAt = now;
            legacyAlert.AcknowledgedByUserId = staffUserId;
        }

        await _db.SaveChangesAsync(ct);
        return Map(emergency);
    }

    public async Task<IReadOnlyList<EmergencyLogDto>> GetLogsAsync(
        Guid emergencyId,
        CancellationToken ct = default)
    {
        var logs = await _db.EmergencyLogs
            .AsNoTracking()
            .Where(l => l.EmergencyId == emergencyId)
            .OrderBy(l => l.CreatedAt)
            .ToListAsync(ct);

        return logs.Select(l => new EmergencyLogDto
        {
            EmergencyLogId = l.EmergencyLogId,
            EmergencyId = l.EmergencyId,
            Action = l.Action,
            FromStatus = l.FromStatus,
            ToStatus = l.ToStatus,
            ActorUserId = l.ActorUserId,
            Note = l.Note,
            CreatedAt = l.CreatedAt
        }).ToList();
    }

    public async Task RaiseAsync(int patientId, string reason, CancellationToken ct = default)
    {
        await CreateEmergencyAsync(
            patientId,
            NormalizeReason(reason),
            EmergencyTriageLevel.Red,
            actorUserId: null,
            ct);
    }

    private async Task<EmergencyDto> CreateEmergencyAsync(
        int patientId,
        string reason,
        EmergencyTriageLevel triageLevel,
        string? actorUserId,
        CancellationToken ct)
    {
        var now = DateTime.UtcNow;
        var patient = await _db.Patients
            .Include(p => p.User)
            .Include(p => p.Doctor).ThenInclude(d => d.User)
            .Include(p => p.FamilyMembers).ThenInclude(f => f.User)
            .FirstOrDefaultAsync(p => p.PatientId == patientId, ct)
            ?? throw new NotFoundException($"Patient #{patientId} not found.");

        var emergency = new EmergencyEntity
        {
            PatientId = patient.PatientId,
            TriageLevel = triageLevel,
            Status = EmergencyStatus.Pending,
            Reason = reason,
            TriggeredAt = now,
            UpdatedAt = now,
            TriggeredByUserId = actorUserId
        };
        _db.Emergencies.Add(emergency);

        _db.EmergencyLogs.Add(new EmergencyLog
        {
            EmergencyId = emergency.EmergencyId,
            Action = EmergencyLogAction.Triggered,
            ToStatus = EmergencyStatus.Pending,
            ActorUserId = actorUserId,
            Note = reason,
            CreatedAt = now
        });

        var alert = new EmergencyAlert
        {
            PatientId = patient.PatientId,
            Reason = reason,
            RaisedAt = now
        };
        _db.EmergencyAlerts.Add(alert);

        patient.ConditionLevel = ConditionLevel.Critical;
        await _db.SaveChangesAsync(ct);

        var payload = JsonSerializer.Serialize(new
        {
            emergencyId = emergency.EmergencyId,
            patientId = patient.PatientId,
            alertId = alert.EmergencyAlertId
        });
        var title = "Emergency SOS";
        var body = $"Patient {patient.User.FullName}: {reason}";

        if (patient.Doctor?.UserId is { Length: > 0 } doctorUserId)
        {
            await _notifications.SendAsync(
                doctorUserId, NotificationType.EmergencyAlert, title, body, payload, ct: ct);
        }

        var hospitalUsers = await _userManager.GetUsersInRoleAsync(RoleNames.ServiceManagement);
        foreach (var u in hospitalUsers)
        {
            await _notifications.SendAsync(
                u.Id, NotificationType.EmergencyAlert, title, body, payload, ct: ct);
        }

        foreach (var fm in patient.FamilyMembers)
        {
            await _notifications.SendAsync(
                fm.UserId, NotificationType.EmergencyAlert, title, body, payload, ct: ct);
        }

        await _scheduler.RescheduleAsync(patient.PatientId, ct);

        return Map(emergency, patient.User.FullName);
    }

    private IQueryable<EmergencyEntity> BaseEmergencyQuery() =>
        _db.Emergencies
            .Include(e => e.Patient).ThenInclude(p => p.User)
            .Include(e => e.AssignedDoctor).ThenInclude(d => d!.User);

    private static string NormalizeReason(string? reason)
    {
        var value = reason?.Trim();
        return string.IsNullOrWhiteSpace(value) ? "Patient triggered SOS." : value;
    }

    private static EmergencyDto Map(EmergencyEntity emergency)
    {
        var patientName = emergency.Patient?.User?.FullName ?? string.Empty;
        return Map(emergency, patientName);
    }

    private static EmergencyDto Map(EmergencyEntity emergency, string patientName) => new()
    {
        EmergencyId = emergency.EmergencyId,
        PatientId = emergency.PatientId,
        PatientName = patientName,
        TriageLevel = emergency.TriageLevel,
        Status = emergency.Status,
        Reason = emergency.Reason,
        TriggeredAt = emergency.TriggeredAt,
        RespondingAt = emergency.RespondingAt,
        ResolvedAt = emergency.ResolvedAt,
        UpdatedAt = emergency.UpdatedAt,
        AssignedDoctorId = emergency.AssignedDoctorId,
        AssignedDoctorName = emergency.AssignedDoctor?.User?.FullName
    };
}
