using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.FollowUpModule;

/// <summary>
/// Creates / queries / acknowledges / resolves <see cref="RiskAlert"/> rows.
/// On a Critical alert, also notifies the assigned doctor and the family
/// members (if any) — never via Firebase, only through the in-app
/// <see cref="INotificationSender"/>.
/// </summary>
public class RiskAlertService : IRiskAlertService
{
    private readonly AppDbContext _db;
    private readonly INotificationSender _notifier;

    public RiskAlertService(AppDbContext db, INotificationSender notifier)
    {
        _db = db;
        _notifier = notifier;
    }

    public async Task<RiskAlertDto> RaiseAsync(
        int patientId,
        AlertType type,
        AlertSeverity severity,
        RiskLevel riskLevel,
        string message,
        long? followUpResponseId = null,
        CancellationToken ct = default)
    {
        var patient = await _db.Patients
            .Include(p => p.Doctor).ThenInclude(d => d.User)
            .Include(p => p.User)
            .Include(p => p.FamilyMembers).ThenInclude(f => f.User)
            .FirstOrDefaultAsync(p => p.PatientId == patientId, ct)
            ?? throw new NotFoundException("Patient not found.");

        var alert = new RiskAlert
        {
            PatientId = patientId,
            DoctorId = patient.DoctorId,
            Type = type,
            Severity = severity,
            RiskLevel = riskLevel,
            Message = message,
            FollowUpResponseId = followUpResponseId,
            RaisedAt = DateTime.UtcNow
        };
        _db.Add(alert);

        // Mirror condition on the patient root if Critical
        if (riskLevel == RiskLevel.Critical && patient.ConditionLevel != ConditionLevel.Critical)
            patient.ConditionLevel = ConditionLevel.Critical;

        await _db.SaveChangesAsync(ct);

        // Notify the assigned doctor in-app (always)
        var titlePrefix = severity switch
        {
            AlertSeverity.Critical => "🚨 Critical alert",
            AlertSeverity.Warning  => "⚠️ Warning",
            _                      => "ℹ️ Info"
        };

        await _notifier.SendAsync(
            patient.Doctor.UserId,
            NotificationType.EmergencyAlert,
            $"{titlePrefix}: {patient.User.FullName}",
            message,
            payloadJson: $"{{\"riskAlertId\":{alert.RiskAlertId},\"patientId\":{patientId}}}",
            ct: ct);

        // Notify family on Critical
        if (severity == AlertSeverity.Critical)
        {
            foreach (var fam in patient.FamilyMembers)
            {
                await _notifier.SendAsync(
                    fam.UserId,
                    NotificationType.EmergencyAlert,
                    $"🚨 {patient.User.FullName} needs attention",
                    message,
                    payloadJson: $"{{\"riskAlertId\":{alert.RiskAlertId},\"patientId\":{patientId}}}",
                    ct: ct);
            }
        }

        return Map(alert, patient.User.FullName);
    }

    public async Task<IReadOnlyList<RiskAlertDto>> GetForDoctorAsync(string doctorUserId, bool onlyOpen = true, CancellationToken ct = default)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == doctorUserId, ct)
            ?? throw new ForbiddenException();

        var q = _db.Set<RiskAlert>()
            .Include(a => a.Patient).ThenInclude(p => p.User)
            .Where(a => a.DoctorId == doctor.DoctorId);

        if (onlyOpen) q = q.Where(a => !a.Resolved);

        var rows = await q.OrderByDescending(a => a.RaisedAt).Take(200).ToListAsync(ct);
        return rows.Select(a => Map(a, a.Patient.User.FullName)).ToList();
    }

    public async Task<IReadOnlyList<RiskAlertDto>> GetForPatientAsync(int patientId, CancellationToken ct = default)
    {
        var rows = await _db.Set<RiskAlert>()
            .Include(a => a.Patient).ThenInclude(p => p.User)
            .Where(a => a.PatientId == patientId)
            .OrderByDescending(a => a.RaisedAt)
            .Take(200)
            .ToListAsync(ct);
        return rows.Select(a => Map(a, a.Patient.User.FullName)).ToList();
    }

    public async Task AcknowledgeAsync(string userId, long alertId, CancellationToken ct = default)
    {
        var alert = await _db.Set<RiskAlert>().FirstOrDefaultAsync(a => a.RiskAlertId == alertId, ct)
            ?? throw new NotFoundException("Alert not found.");
        alert.Acknowledged = true;
        alert.AcknowledgedAt = DateTime.UtcNow;
        alert.AcknowledgedByUserId = userId;
        await _db.SaveChangesAsync(ct);
    }

    public async Task ResolveAsync(string userId, long alertId, ResolveAlertCommand cmd, CancellationToken ct = default)
    {
        var alert = await _db.Set<RiskAlert>().FirstOrDefaultAsync(a => a.RiskAlertId == alertId, ct)
            ?? throw new NotFoundException("Alert not found.");
        alert.Resolved = true;
        alert.ResolvedAt = DateTime.UtcNow;
        alert.ResolutionNotes = cmd.Notes;
        if (!alert.Acknowledged)
        {
            alert.Acknowledged = true;
            alert.AcknowledgedAt = alert.ResolvedAt;
            alert.AcknowledgedByUserId = userId;
        }
        await _db.SaveChangesAsync(ct);
    }

    public async Task<IReadOnlyList<DoctorDashboardPatientDto>> GetDashboardAsync(string doctorUserId, CancellationToken ct = default)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == doctorUserId, ct)
            ?? throw new ForbiddenException();

        var patients = await _db.Patients
            .Include(p => p.User)
            .Where(p => p.DoctorId == doctor.DoctorId)
            .ToListAsync(ct);

        if (patients.Count == 0) return Array.Empty<DoctorDashboardPatientDto>();

        var ids = patients.Select(p => p.PatientId).ToList();

        var openAlerts = await _db.Set<RiskAlert>()
            .Where(a => ids.Contains(a.PatientId) && !a.Resolved)
            .GroupBy(a => a.PatientId)
            .Select(g => new { PatientId = g.Key, Count = g.Count() })
            .ToListAsync(ct);

        var lastResp = await _db.Set<FollowUpResponse>()
            .Where(r => ids.Contains(r.PatientId))
            .GroupBy(r => r.PatientId)
            .Select(g => g.OrderByDescending(x => x.CreatedAt).First())
            .ToListAsync(ct);

        var activePlans = await _db.Set<FollowUpPlan>()
            .Where(p => ids.Contains(p.PatientId) && p.Status == FollowUpPlanStatus.Active)
            .ToListAsync(ct);

        var rows = patients.Select(p =>
        {
            var alerts = openAlerts.FirstOrDefault(x => x.PatientId == p.PatientId)?.Count ?? 0;
            var last = lastResp.FirstOrDefault(x => x.PatientId == p.PatientId);
            var plan = activePlans.FirstOrDefault(x => x.PatientId == p.PatientId);

            // RiskLevel for the dashboard = max of (last response risk, condition mapping)
            var conditionRisk = p.ConditionLevel switch
            {
                ConditionLevel.Critical => RiskLevel.Critical,
                ConditionLevel.Medium   => RiskLevel.Moderate,
                _                       => RiskLevel.Stable
            };
            var risk = (RiskLevel)Math.Max((int)conditionRisk, (int)(last?.RiskLevel ?? RiskLevel.Stable));

            return new DoctorDashboardPatientDto
            {
                PatientId = p.PatientId,
                FullName = p.User.FullName,
                ConditionLevel = p.ConditionLevel,
                RiskLevel = risk,
                OpenAlerts = alerts,
                LastCheckInAt = last?.CreatedAt,
                LastStatus = last?.Status,
                NextPromptAt = plan?.NextPromptAt,
                HasActivePlan = plan != null
            };
        })
        // Critical → Moderate → Stable, then most recent open alert at top
        .OrderByDescending(x => (int)x.RiskLevel)
        .ThenByDescending(x => x.OpenAlerts)
        .ThenByDescending(x => x.LastCheckInAt)
        .ToList();

        return rows;
    }

    private static RiskAlertDto Map(RiskAlert a, string patientName) => new()
    {
        RiskAlertId = a.RiskAlertId,
        PatientId = a.PatientId,
        PatientName = patientName,
        Type = a.Type,
        Severity = a.Severity,
        RiskLevel = a.RiskLevel,
        Message = a.Message,
        RaisedAt = a.RaisedAt,
        Acknowledged = a.Acknowledged,
        AcknowledgedAt = a.AcknowledgedAt,
        Resolved = a.Resolved,
        ResolvedAt = a.ResolvedAt
    };
}
