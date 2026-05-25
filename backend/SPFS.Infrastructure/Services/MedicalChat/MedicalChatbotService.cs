using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.MedicalChat;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services.MedicalChat;

public class MedicalChatbotService : IMedicalChatbotService
{
    private const string SenderPatient = "Patient";
    private const string SenderAssistant = "Assistant";
    private const string SeverityNormal = "normal";
    private const string SeverityModerate = "moderate";
    private const string SeverityCritical = "critical";

    private readonly AppDbContext _db;
    private readonly IChatbotAiProvider _aiProvider;
    private readonly ChatbotOptions _options;
    private readonly ILogger<MedicalChatbotService> _logger;

    public MedicalChatbotService(
        AppDbContext db,
        IChatbotAiProvider aiProvider,
        IOptions<ChatbotOptions> options,
        ILogger<MedicalChatbotService> logger)
    {
        _db = db;
        _aiProvider = aiProvider;
        _options = options.Value;
        _logger = logger;
    }

    public async Task<int> CreateSessionAsync(
        string patientUserId,
        CreateMedicalChatSessionRequest request,
        CancellationToken ct = default)
    {
        var patientId = await GetPatientIdAsync(patientUserId, ct);
        var now = DateTime.UtcNow;
        var title = string.IsNullOrWhiteSpace(request.Title)
            ? "Symptoms consultation"
            : request.Title.Trim();

        if (title.Length > 200)
        {
            title = title[..200];
        }

        var session = new MedicalChatSession
        {
            PatientId = patientId,
            Title = title,
            CreatedAt = now,
            UpdatedAt = now,
            IsClosed = false
        };

        _db.MedicalChatSessions.Add(session);
        await _db.SaveChangesAsync(ct);
        return session.Id;
    }

    public async Task<IReadOnlyList<MedicalChatSessionDto>> GetSessionsAsync(
        string patientUserId,
        CancellationToken ct = default)
    {
        var patientId = await GetPatientIdAsync(patientUserId, ct);

        return await _db.MedicalChatSessions
            .AsNoTracking()
            .Where(s => s.PatientId == patientId)
            .OrderByDescending(s => s.UpdatedAt)
            .Select(s => ToSessionDto(s))
            .ToListAsync(ct);
    }

    public async Task<MedicalChatSessionDetailsDto> GetSessionAsync(
        string patientUserId,
        int sessionId,
        CancellationToken ct = default)
    {
        var patientId = await GetPatientIdAsync(patientUserId, ct);
        var session = await _db.MedicalChatSessions
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.Id == sessionId && s.PatientId == patientId, ct)
            ?? throw new NotFoundException("Medical chat session was not found.");

        var messages = await _db.MedicalChatMessages
            .AsNoTracking()
            .Where(m => m.SessionId == session.Id)
            .OrderBy(m => m.CreatedAt)
            .ThenBy(m => m.Id)
            .Select(m => ToMessageDto(m))
            .ToListAsync(ct);

        return new MedicalChatSessionDetailsDto
        {
            Session = ToSessionDto(session),
            Messages = messages
        };
    }

    public async Task<MedicalChatResponseDto> SendMessageAsync(
        string patientUserId,
        int sessionId,
        SendMedicalChatMessageRequest request,
        CancellationToken ct = default)
    {
        var message = request.Message?.Trim() ?? string.Empty;
        if (string.IsNullOrWhiteSpace(message))
        {
            throw new AppException("Message is required.");
        }

        if (message.Length > 2000)
        {
            throw new AppException("Message must be 2000 characters or fewer.");
        }

        var patientId = await GetPatientIdAsync(patientUserId, ct);
        var session = await _db.MedicalChatSessions
            .FirstOrDefaultAsync(s => s.Id == sessionId && s.PatientId == patientId, ct)
            ?? throw new NotFoundException("Medical chat session was not found.");

        if (session.IsClosed)
        {
            throw new AppException("This medical chat session is closed.");
        }

        var now = DateTime.UtcNow;
        _db.MedicalChatMessages.Add(new MedicalChatMessage
        {
            SessionId = session.Id,
            SenderRole = SenderPatient,
            Content = message,
            CreatedAt = now
        });
        session.UpdatedAt = now;
        await _db.SaveChangesAsync(ct);

        var analysis = await AnalyzeWithSafetyAsync(message, ct);
        var response = analysis.Response;

        var assistantMessage = new MedicalChatMessage
        {
            SessionId = session.Id,
            SenderRole = SenderAssistant,
            Content = TrimRequired(response.Reply, 4000),
            Severity = response.Severity,
            SuggestedSpecialty = TrimMax(response.PrimarySpecialty, 150),
            EmergencyAdvice = TrimMax(response.EmergencyAdvice, 1000),
            CreatedAt = DateTime.UtcNow
        };

        _db.MedicalChatMessages.Add(assistantMessage);
        session.LatestSeverity = response.Severity;
        session.PrimarySpecialty = response.PrimarySpecialty;
        session.UpdatedAt = assistantMessage.CreatedAt;

        await _db.SaveChangesAsync(ct);
        return response;
    }

    public MedicalChatDebugConfigDto GetDebugConfig()
    {
        return new MedicalChatDebugConfigDto
        {
            Provider = string.IsNullOrWhiteSpace(_options.Provider)
                ? "Claude"
                : _options.Provider,
            Model = _options.Model,
            ApiKeyConfigured = !string.IsNullOrWhiteSpace(_options.ApiKey),
            BaseUrl = _options.BaseUrl,
            EmergencyPhoneNumber = EmergencyPhoneNumber
        };
    }

    public async Task<MedicalChatDebugTestResponseDto> DebugAnalyzeAsync(
        string message,
        CancellationToken ct = default)
    {
        var trimmed = message?.Trim() ?? string.Empty;
        if (string.IsNullOrWhiteSpace(trimmed))
        {
            throw new AppException("Message is required.");
        }

        if (trimmed.Length > 2000)
        {
            throw new AppException("Message must be 2000 characters or fewer.");
        }

        var analysis = await AnalyzeWithSafetyAsync(trimmed, ct);
        return new MedicalChatDebugTestResponseDto
        {
            Success = true,
            AiUsed = analysis.ClaudeUsed,
            ClaudeUsed = analysis.ClaudeUsed,
            FallbackUsed = analysis.Response.FallbackUsed == true,
            FallbackReason = analysis.Response.FallbackReason,
            Reply = analysis.Response.Reply,
            Severity = analysis.Response.Severity,
            PrimarySpecialty = analysis.Response.PrimarySpecialty,
            Response = analysis.Response
        };
    }

    private async Task<(MedicalChatResponseDto Response, bool ClaudeUsed)>
        AnalyzeWithSafetyAsync(string message, CancellationToken ct)
    {
        var provider = string.IsNullOrWhiteSpace(_options.Provider)
            ? "Claude"
            : _options.Provider.Trim();

        _logger.LogInformation(
            "Medical chatbot configuration. Provider={Provider}, Model={Model}, ApiKeyConfigured={ApiKeyConfigured}, EmergencyPhoneNumber={EmergencyPhoneNumber}",
            provider,
            _options.Model,
            !string.IsNullOrWhiteSpace(_options.ApiKey),
            EmergencyPhoneNumber);

        string? fallbackReason = null;
        if (!provider.Equals("Claude", StringComparison.OrdinalIgnoreCase))
        {
            fallbackReason = "UnknownProvider";
        }
        else if (string.IsNullOrWhiteSpace(_options.ApiKey))
        {
            fallbackReason = "MissingApiKey";
        }
        else
        {
            var aiResult = await _aiProvider.AnalyzeAsync(
                message,
                EmergencyPhoneNumber,
                ct);

            if (aiResult.Succeeded && aiResult.Response is not null)
            {
                var safeResponse = NormalizeResponse(aiResult.Response);
                safeResponse.FallbackUsed = false;
                safeResponse.FallbackReason = null;
                return (safeResponse, true);
            }

            fallbackReason = string.IsNullOrWhiteSpace(aiResult.FailureReason)
                ? "UnknownError"
                : aiResult.FailureReason;
        }

        _logger.LogInformation(
            "Medical chatbot fallback used. Reason: {FallbackReason}",
            fallbackReason);

        var fallback = MedicalChatFallbackAnalyzer.Analyze(
            message,
            EmergencyPhoneNumber,
            fallbackReason);
        return (NormalizeResponse(fallback), false);
    }

    private MedicalChatResponseDto NormalizeResponse(MedicalChatResponseDto response)
    {
        var severity = NormalizeSeverity(response.Severity);
        var originalPrimary = string.IsNullOrWhiteSpace(response.PrimarySpecialty)
            ? "Internal Medicine"
            : response.PrimarySpecialty.Trim();
        var primary = severity == SeverityCritical
            ? "Emergency Medicine"
            : originalPrimary;

        var suggested = response.SuggestedSpecialties
            .Where(s => !string.IsNullOrWhiteSpace(s))
            .Select(s => s.Trim())
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToList();

        if (suggested.Count == 0)
        {
            suggested.Add(primary);
        }

        if (severity == SeverityCritical)
        {
            suggested.RemoveAll(s => s.Equals(
                "Emergency Medicine",
                StringComparison.OrdinalIgnoreCase));
            suggested.Insert(0, "Emergency Medicine");

            if (!originalPrimary.Equals("Emergency Medicine", StringComparison.OrdinalIgnoreCase) &&
                !suggested.Contains(originalPrimary, StringComparer.OrdinalIgnoreCase))
            {
                suggested.Add(originalPrimary);
            }
        }

        var emergencyAdvice = severity == SeverityCritical
            ? EnsureEmergencyAdvice(response.EmergencyAdvice, response.Reply)
            : null;

        return new MedicalChatResponseDto
        {
            Reply = TrimRequired(
                string.IsNullOrWhiteSpace(response.Reply)
                    ? MedicalChatFallbackAnalyzer.Analyze(
                        string.Empty,
                        EmergencyPhoneNumber,
                        "ClaudeParseError").Reply
                    : response.Reply.Trim(),
                4000),
            PrimarySpecialty = TrimRequired(primary, 150),
            SuggestedSpecialties = suggested,
            Severity = severity,
            EmergencyAdvice = emergencyAdvice,
            FollowUpQuestions = response.FollowUpQuestions
                .Where(q => !string.IsNullOrWhiteSpace(q))
                .Select(q => q.Trim())
                .Take(2)
                .ToArray(),
            AmbulanceNumber = severity == SeverityCritical ? EmergencyPhoneNumber : null,
            FallbackUsed = response.FallbackUsed,
            FallbackReason = response.FallbackReason
        };
    }

    private string EnsureEmergencyAdvice(string? advice, string? reply)
    {
        if (string.IsNullOrWhiteSpace(advice))
        {
            if (ContainsArabic(reply))
            {
                return $"هذه الأعراض قد تكون طارئة. اتصل بالإسعاف فورًا على {EmergencyPhoneNumber} أو اذهب إلى أقرب طوارئ.";
            }

            return $"These symptoms may be an emergency. Call an ambulance immediately at {EmergencyPhoneNumber} or go to the nearest emergency department.";
        }

        var trimmed = advice.Trim();
        return trimmed.Contains(EmergencyPhoneNumber, StringComparison.Ordinal)
            ? trimmed
            : ContainsArabic(trimmed)
                ? $"{trimmed} رقم الإسعاف: {EmergencyPhoneNumber}."
                : $"{trimmed} Ambulance number: {EmergencyPhoneNumber}.";
    }

    private static bool ContainsArabic(string? value) =>
        !string.IsNullOrWhiteSpace(value) &&
        value.Any(ch => ch >= '\u0600' && ch <= '\u06FF');

    private async Task<int> GetPatientIdAsync(string patientUserId, CancellationToken ct)
    {
        var patientId = await _db.Patients
            .AsNoTracking()
            .Where(p => p.UserId == patientUserId)
            .Select(p => p.PatientId)
            .FirstOrDefaultAsync(ct);

        return patientId > 0
            ? patientId
            : throw new ForbiddenException("Caller is not a registered patient.");
    }

    private string EmergencyPhoneNumber =>
        string.IsNullOrWhiteSpace(_options.EmergencyPhoneNumber)
            ? "123"
            : _options.EmergencyPhoneNumber.Trim();

    private static string NormalizeSeverity(string? severity)
    {
        var normalized = severity?.Trim().ToLowerInvariant();
        return normalized is SeverityNormal or SeverityModerate or SeverityCritical
            ? normalized
            : SeverityNormal;
    }

    private static MedicalChatSessionDto ToSessionDto(MedicalChatSession session) =>
        new()
        {
            Id = session.Id,
            Title = session.Title,
            LatestSeverity = session.LatestSeverity,
            PrimarySpecialty = session.PrimarySpecialty,
            CreatedAt = session.CreatedAt,
            UpdatedAt = session.UpdatedAt
        };

    private static MedicalChatMessageDto ToMessageDto(MedicalChatMessage message) =>
        new()
        {
            Id = message.Id,
            SessionId = message.SessionId,
            SenderRole = message.SenderRole,
            Content = message.Content,
            Severity = message.Severity,
            SuggestedSpecialty = message.SuggestedSpecialty,
            EmergencyAdvice = message.EmergencyAdvice,
            CreatedAt = message.CreatedAt
        };

    private static string? TrimMax(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return null;
        }

        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }

    private static string TrimRequired(string value, int maxLength)
    {
        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }
}
