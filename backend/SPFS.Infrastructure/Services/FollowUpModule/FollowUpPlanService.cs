using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.FollowUpModule;

/// <summary>
/// Doctor-authored follow-up plans + patient response submission.
///
/// Frequency by RiskLevel:
///   Stable    → 1/day  (every 24h)
///   Moderate  → 2/day  (every 12h)
///   Critical  → 4/day  (every  6h)
/// </summary>
public class FollowUpPlanService : IFollowUpPlanService
{
    private readonly AppDbContext _db;
    private readonly INotificationSender _notifier;
    private readonly IRiskScoringService _scoring;
    private readonly IRiskAlertService _alerts;
    private readonly ILogger<FollowUpPlanService> _log;

    public FollowUpPlanService(
        AppDbContext db,
        INotificationSender notifier,
        IRiskScoringService scoring,
        IRiskAlertService alerts,
        ILogger<FollowUpPlanService> log)
    {
        _db = db;
        _notifier = notifier;
        _scoring = scoring;
        _alerts = alerts;
        _log = log;
    }

    // ────────────────────────── helpers ──────────────────────────

    public static TimeSpan IntervalFor(RiskLevel level) => level switch
    {
        RiskLevel.Stable   => TimeSpan.FromDays(1),
        RiskLevel.Moderate => TimeSpan.FromHours(12),
        RiskLevel.Critical => TimeSpan.FromHours(6),
        _ => TimeSpan.FromDays(1)
    };

    private async Task<Doctor> RequireDoctorAsync(string userId, CancellationToken ct)
    {
        var d = await _db.Doctors.FirstOrDefaultAsync(x => x.UserId == userId, ct);
        return d ?? throw new ForbiddenException("No doctor profile.");
    }

    private static FollowUpPlanDto Map(FollowUpPlan p, string patientName) => new()
    {
        FollowUpPlanId = p.FollowUpPlanId,
        PatientId = p.PatientId,
        PatientName = patientName,
        DoctorId = p.DoctorId,
        RiskLevel = p.RiskLevel,
        DurationDays = p.DurationDays,
        StartDate = p.StartDate,
        EndDate = p.EndDate,
        Status = p.Status,
        NextPromptAt = p.NextPromptAt,
        LastPromptAt = p.LastPromptAt,
        Notes = p.Notes,
        Questions = p.Questions
            .OrderBy(q => q.SortOrder)
            .Select(q => new FollowUpQuestionDto
            {
                FollowUpQuestionId = q.FollowUpQuestionId,
                Code = q.Code,
                Text = q.Text,
                SortOrder = q.SortOrder,
                IsRequired = q.IsRequired
            }).ToList()
    };

    private static List<FollowUpQuestion> BuildBuiltInQuestions() => new()
    {
        new FollowUpQuestion { Code = "fever",            Text = "Do you have a fever?",          SortOrder = 1, IsRequired = true },
        new FollowUpQuestion { Code = "pain",             Text = "Are you in pain?",              SortOrder = 2, IsRequired = true },
        new FollowUpQuestion { Code = "medication_taken", Text = "Did you take your medication?", SortOrder = 3, IsRequired = true },
        new FollowUpQuestion { Code = "need_help",        Text = "Do you need help right now?",   SortOrder = 4, IsRequired = true },
    };

    // ────────────────────────── plan CRUD ──────────────────────────

    public async Task<FollowUpPlanDto> CreatePlanAsync(string doctorUserId, CreateFollowUpPlanCommand cmd, CancellationToken ct = default)
    {
        var doctor = await RequireDoctorAsync(doctorUserId, ct);

        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == cmd.PatientId, ct)
            ?? throw new NotFoundException("Patient not found.");

        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("This patient is not assigned to you.");

        // End any active plans first.
        var existingActive = await _db.Set<FollowUpPlan>()
            .Where(x => x.PatientId == patient.PatientId && x.Status == FollowUpPlanStatus.Active)
            .ToListAsync(ct);
        foreach (var p in existingActive)
        {
            p.Status = FollowUpPlanStatus.Ended;
            p.UpdatedAt = DateTime.UtcNow;
        }

        var duration = cmd.DurationDays <= 0 ? 7 : cmd.DurationDays;
        var now = DateTime.UtcNow;

        var plan = new FollowUpPlan
        {
            PatientId = patient.PatientId,
            DoctorId = doctor.DoctorId,
            RiskLevel = cmd.RiskLevel,
            DurationDays = duration,
            StartDate = now,
            EndDate = now.AddDays(duration),
            Status = FollowUpPlanStatus.Active,
            NextPromptAt = now,        // first prompt fires on next worker tick
            Notes = cmd.Notes,
            CreatedAt = now
        };

        // Built-ins
        var qs = BuildBuiltInQuestions();
        var customStart = qs.Count + 1;
        int idx = 0;
        foreach (var extra in cmd.ExtraQuestions ?? new())
        {
            if (string.IsNullOrWhiteSpace(extra.Text)) continue;
            var code = string.IsNullOrWhiteSpace(extra.Code) ? $"custom_{++idx}" : extra.Code.Trim().ToLowerInvariant();
            qs.Add(new FollowUpQuestion
            {
                Code = code,
                Text = extra.Text.Trim(),
                SortOrder = customStart + idx,
                IsRequired = extra.IsRequired
            });
        }
        foreach (var q in qs) plan.Questions.Add(q);

        _db.Add(plan);
        await _db.SaveChangesAsync(ct);

        _log.LogInformation("FollowUpPlan {PlanId} created for patient {PatientId} (risk={Risk}, {Days}d).",
            plan.FollowUpPlanId, plan.PatientId, plan.RiskLevel, plan.DurationDays);

        return Map(plan, patient.User.FullName);
    }

    public async Task<FollowUpPlanDto> UpdatePlanAsync(string doctorUserId, int planId, UpdateFollowUpPlanCommand cmd, CancellationToken ct = default)
    {
        var doctor = await RequireDoctorAsync(doctorUserId, ct);
        var plan = await _db.Set<FollowUpPlan>()
            .Include(p => p.Questions)
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .FirstOrDefaultAsync(p => p.FollowUpPlanId == planId, ct)
            ?? throw new NotFoundException("Plan not found.");

        if (plan.DoctorId != doctor.DoctorId) throw new ForbiddenException();

        if (cmd.RiskLevel.HasValue) plan.RiskLevel = cmd.RiskLevel.Value;
        if (cmd.DurationDays is > 0)
        {
            plan.DurationDays = cmd.DurationDays.Value;
            plan.EndDate = plan.StartDate.AddDays(cmd.DurationDays.Value);
        }
        if (cmd.Notes is not null) plan.Notes = cmd.Notes;

        plan.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync(ct);
        return Map(plan, plan.Patient.User.FullName);
    }

    public async Task PausePlanAsync(string doctorUserId, int planId, CancellationToken ct = default)
        => await SetStatusAsync(doctorUserId, planId, FollowUpPlanStatus.Paused, ct);

    public async Task ResumePlanAsync(string doctorUserId, int planId, CancellationToken ct = default)
        => await SetStatusAsync(doctorUserId, planId, FollowUpPlanStatus.Active, ct);

    public async Task EndPlanAsync(string doctorUserId, int planId, CancellationToken ct = default)
        => await SetStatusAsync(doctorUserId, planId, FollowUpPlanStatus.Ended, ct);

    private async Task SetStatusAsync(string doctorUserId, int planId, FollowUpPlanStatus status, CancellationToken ct)
    {
        var doctor = await RequireDoctorAsync(doctorUserId, ct);
        var plan = await _db.Set<FollowUpPlan>().FirstOrDefaultAsync(p => p.FollowUpPlanId == planId, ct)
            ?? throw new NotFoundException("Plan not found.");
        if (plan.DoctorId != doctor.DoctorId) throw new ForbiddenException();

        plan.Status = status;
        plan.UpdatedAt = DateTime.UtcNow;
        plan.NextPromptAt = status == FollowUpPlanStatus.Active
            ? DateTime.UtcNow.Add(IntervalFor(plan.RiskLevel))
            : null;
        await _db.SaveChangesAsync(ct);
    }

    public async Task<FollowUpPlanDto?> GetActivePlanForPatientAsync(int patientId, CancellationToken ct = default)
    {
        var plan = await _db.Set<FollowUpPlan>()
            .Include(p => p.Questions)
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .Where(p => p.PatientId == patientId && p.Status == FollowUpPlanStatus.Active)
            .OrderByDescending(p => p.CreatedAt)
            .FirstOrDefaultAsync(ct);
        return plan == null ? null : Map(plan, plan.Patient.User.FullName);
    }

    public async Task<IReadOnlyList<FollowUpPlanDto>> GetPlansForDoctorAsync(string doctorUserId, CancellationToken ct = default)
    {
        var doctor = await RequireDoctorAsync(doctorUserId, ct);
        var plans = await _db.Set<FollowUpPlan>()
            .Include(p => p.Questions)
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .Where(p => p.DoctorId == doctor.DoctorId)
            .OrderByDescending(p => p.CreatedAt)
            .ToListAsync(ct);
        return plans.Select(p => Map(p, p.Patient.User.FullName)).ToList();
    }

    // ────────────────────────── responses ──────────────────────────

    public async Task<FollowUpResponseDto> SubmitResponseAsync(int patientId, SubmitFollowUpResponseCommand cmd, bool submittedByFamily, CancellationToken ct = default)
    {
        var plan = await _db.Set<FollowUpPlan>()
            .Include(p => p.Questions)
            .FirstOrDefaultAsync(p => p.FollowUpPlanId == cmd.FollowUpPlanId, ct)
            ?? throw new NotFoundException("Plan not found.");

        if (plan.PatientId != patientId)
            throw new ForbiddenException("Plan does not belong to this patient.");

        if (plan.Status is FollowUpPlanStatus.Ended or FollowUpPlanStatus.Completed)
            throw new AppException("Plan is no longer active.");

        var codesById = plan.Questions.ToDictionary(q => q.FollowUpQuestionId, q => q.Code);
        var (score, level) = _scoring.Score(cmd, codesById);

        var response = new FollowUpResponse
        {
            FollowUpPlanId = plan.FollowUpPlanId,
            PatientId = patientId,
            Status = cmd.Status,
            Comment = cmd.Comment,
            RiskScore = score,
            RiskLevel = level,
            SubmittedByFamily = submittedByFamily,
            CreatedAt = DateTime.UtcNow
        };

        foreach (var a in cmd.Answers)
        {
            var code = codesById.TryGetValue(a.FollowUpQuestionId, out var c) ? c : a.QuestionCode;
            response.Answers.Add(new FollowUpAnswer
            {
                FollowUpQuestionId = a.FollowUpQuestionId,
                QuestionCode = code,
                Answer = a.Answer,
                Points = RiskScoringService.ScorePoints(code, a.Answer)
            });
        }

        _db.Add(response);

        // bump plan cadence & mirror condition level on Patient if Critical
        plan.LastPromptAt = DateTime.UtcNow;
        plan.NextPromptAt = DateTime.UtcNow.Add(IntervalFor(plan.RiskLevel));
        plan.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync(ct);

        // Escalation rules
        if (level == RiskLevel.Critical)
        {
            await _alerts.RaiseAsync(
                patientId,
                cmd.Status == PatientResponseStatus.Emergency ? AlertType.EmergencyResponse : AlertType.HighRiskScore,
                AlertSeverity.Critical,
                level,
                cmd.Status == PatientResponseStatus.Emergency
                    ? "Patient signalled an EMERGENCY."
                    : $"High risk score ({score}) on follow-up check-in.",
                response.FollowUpResponseId,
                ct);
        }
        else if (level == RiskLevel.Moderate)
        {
            await _alerts.RaiseAsync(patientId, AlertType.HighRiskScore, AlertSeverity.Warning, level,
                $"Moderate risk score ({score}).", response.FollowUpResponseId, ct);
        }

        // 3+ NotGood in 7d → also alert
        if (cmd.Status == PatientResponseStatus.NotGood)
        {
            var since = DateTime.UtcNow.AddDays(-7);
            var notGoodCount = await _db.Set<FollowUpResponse>()
                .CountAsync(r => r.PatientId == patientId && r.Status == PatientResponseStatus.NotGood && r.CreatedAt >= since, ct);
            if (notGoodCount >= 3)
            {
                await _alerts.RaiseAsync(patientId, AlertType.RepeatedNotGood, AlertSeverity.Warning, RiskLevel.Moderate,
                    $"{notGoodCount} \"Not Good\" responses in the last 7 days.", response.FollowUpResponseId, ct);
            }
        }

        return new FollowUpResponseDto
        {
            FollowUpResponseId = response.FollowUpResponseId,
            FollowUpPlanId = response.FollowUpPlanId,
            PatientId = response.PatientId,
            Status = response.Status,
            RiskScore = response.RiskScore,
            RiskLevel = response.RiskLevel,
            Comment = response.Comment,
            SubmittedByFamily = response.SubmittedByFamily,
            CreatedAt = response.CreatedAt,
            Answers = response.Answers.Select(a => new FollowUpAnswerDto
            {
                FollowUpQuestionId = a.FollowUpQuestionId,
                QuestionCode = a.QuestionCode,
                Answer = a.Answer,
                Points = a.Points
            }).ToList()
        };
    }

    public async Task<IReadOnlyList<FollowUpResponseDto>> GetResponseHistoryAsync(int patientId, int take = 50, CancellationToken ct = default)
    {
        var rows = await _db.Set<FollowUpResponse>()
            .Include(r => r.Answers)
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.CreatedAt)
            .Take(take)
            .ToListAsync(ct);

        return rows.Select(r => new FollowUpResponseDto
        {
            FollowUpResponseId = r.FollowUpResponseId,
            FollowUpPlanId = r.FollowUpPlanId,
            PatientId = r.PatientId,
            Status = r.Status,
            RiskScore = r.RiskScore,
            RiskLevel = r.RiskLevel,
            Comment = r.Comment,
            SubmittedByFamily = r.SubmittedByFamily,
            CreatedAt = r.CreatedAt,
            Answers = r.Answers.Select(a => new FollowUpAnswerDto
            {
                FollowUpQuestionId = a.FollowUpQuestionId,
                QuestionCode = a.QuestionCode,
                Answer = a.Answer,
                Points = a.Points
            }).ToList()
        }).ToList();
    }

    // ────────────────────────── worker ──────────────────────────

    public async Task<int> ProcessDuePromptsAsync(CancellationToken ct = default)
    {
        var now = DateTime.UtcNow;

        var due = await _db.Set<FollowUpPlan>()
            .Include(p => p.Patient).ThenInclude(p => p.User)
            .Where(p => p.Status == FollowUpPlanStatus.Active
                        && p.NextPromptAt != null
                        && p.NextPromptAt <= now
                        && p.EndDate >= now)
            .Take(200)
            .ToListAsync(ct);

        // Auto-complete plans whose window has closed
        var expired = await _db.Set<FollowUpPlan>()
            .Where(p => p.Status == FollowUpPlanStatus.Active && p.EndDate < now)
            .ToListAsync(ct);
        foreach (var e in expired)
        {
            e.Status = FollowUpPlanStatus.Completed;
            e.NextPromptAt = null;
            e.UpdatedAt = now;
        }

        foreach (var plan in due)
        {
            await _notifier.SendAsync(
                plan.Patient.UserId,
                NotificationType.FollowUp,
                "How are you feeling today?",
                "Tap to answer a few quick questions for your doctor.",
                payloadJson: $"{{\"followUpPlanId\":{plan.FollowUpPlanId}}}",
                ct: ct);

            plan.LastPromptAt = now;
            plan.NextPromptAt = now.Add(IntervalFor(plan.RiskLevel));
            plan.UpdatedAt = now;
        }

        if (due.Count + expired.Count > 0)
        {
            await _db.SaveChangesAsync(ct);
            _log.LogInformation("Follow-up worker: {Sent} prompts sent, {Closed} plans auto-completed.", due.Count, expired.Count);
        }

        return due.Count;
    }
}
