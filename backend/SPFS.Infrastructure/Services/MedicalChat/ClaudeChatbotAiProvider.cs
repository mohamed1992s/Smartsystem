using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SPFS.Application.DTOs.MedicalChat;
using SPFS.Application.Interfaces;

namespace SPFS.Infrastructure.Services.MedicalChat;

public class ClaudeChatbotAiProvider : IChatbotAiProvider
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        PropertyNameCaseInsensitive = true,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
    };

    private readonly HttpClient _httpClient;
    private readonly ChatbotOptions _options;
    private readonly ILogger<ClaudeChatbotAiProvider> _logger;

    public ClaudeChatbotAiProvider(
        HttpClient httpClient,
        IOptions<ChatbotOptions> options,
        ILogger<ClaudeChatbotAiProvider> logger)
    {
        _httpClient = httpClient;
        _options = options.Value;
        _logger = logger;
    }

    public async Task<MedicalChatProviderResult> AnalyzeAsync(
        string patientMessage,
        string emergencyPhoneNumber,
        CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(_options.ApiKey))
        {
            return MedicalChatProviderResult.Failure("MissingApiKey");
        }

        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, _options.BaseUrl);
            request.Headers.TryAddWithoutValidation("x-api-key", _options.ApiKey);
            request.Headers.TryAddWithoutValidation(
                "anthropic-version",
                string.IsNullOrWhiteSpace(_options.AnthropicVersion)
                    ? "2023-06-01"
                    : _options.AnthropicVersion);
            request.Headers.Accept.Add(
                new MediaTypeWithQualityHeaderValue("application/json"));

            var body = new
            {
                model = _options.Model,
                max_tokens = _options.MaxTokens <= 0 ? 1200 : _options.MaxTokens,
                system = BuildSystemPrompt(emergencyPhoneNumber),
                messages = new[]
                {
                    new
                    {
                        role = "user",
                        content = patientMessage
                    }
                }
            };

            request.Content = new StringContent(
                JsonSerializer.Serialize(body, JsonOptions),
                Encoding.UTF8,
                "application/json");

            using var response = await _httpClient.SendAsync(request, ct);
            if (!response.IsSuccessStatusCode)
            {
                var failureReason = ClassifyHttpFailure(response.StatusCode);
                _logger.LogWarning(
                    "Claude chatbot request failed with status {StatusCode}. Category={FailureReason}",
                    (int)response.StatusCode,
                    failureReason);
                return MedicalChatProviderResult.Failure(failureReason);
            }

            var raw = await response.Content.ReadAsStringAsync(ct);
            var text = ExtractClaudeText(raw);
            if (string.IsNullOrWhiteSpace(text))
            {
                return MedicalChatProviderResult.Failure("ClaudeParseError");
            }

            var json = ExtractFirstJsonObject(RemoveJsonFences(text));
            if (string.IsNullOrWhiteSpace(json))
            {
                return MedicalChatProviderResult.Failure("ClaudeParseError");
            }

            var payload = JsonSerializer.Deserialize<ClaudeMedicalChatPayload>(
                json,
                JsonOptions);
            var parsed = ToResponse(payload);
            return parsed is null
                ? MedicalChatProviderResult.Failure("ClaudeParseError")
                : MedicalChatProviderResult.Success(parsed);
        }
        catch (OperationCanceledException)
        {
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Claude chatbot request failed safely");
            return MedicalChatProviderResult.Failure("UnknownError");
        }
    }

    private static string ClassifyHttpFailure(System.Net.HttpStatusCode statusCode) =>
        statusCode switch
        {
            System.Net.HttpStatusCode.Unauthorized or System.Net.HttpStatusCode.Forbidden => "ClaudeUnauthorized",
            System.Net.HttpStatusCode.BadRequest => "ClaudeBadRequest",
            (System.Net.HttpStatusCode)429 => "ClaudeRateLimited",
            _ => "ClaudeHttpError"
        };

    private static string BuildSystemPrompt(string emergencyPhoneNumber) =>
        $$"""
        You are a safe medical triage assistant for a healthcare app.
        You are NOT a doctor and you do NOT provide final diagnosis.
        You do NOT prescribe medication.
        You do NOT change medication dosage.
        You do NOT tell the patient to stop medication.
        Your role is to:
        - understand symptoms
        - give safe general advice
        - suggest the most suitable medical specialty
        - classify severity as normal, moderate, or critical
        - if critical, advise emergency care immediately and include ambulance number {{emergencyPhoneNumber}}
        - reply in the same language as the patient
        - ask 1 or 2 follow-up questions when useful
        Return ONLY valid JSON.

        Critical symptoms include:
        - severe chest pain
        - shortness of breath
        - fainting
        - severe bleeding
        - seizures
        - stroke symptoms
        - sudden weakness on one side
        - difficulty speaking
        - severe allergic reaction
        - severe abdominal pain with danger signs
        - suicidal or self-harm statements

        JSON schema:
        {
          "reply": "patient-friendly reply in same language",
          "primarySpecialty": "Internal Medicine",
          "suggestedSpecialties": ["Internal Medicine"],
          "severity": "normal",
          "emergencyAdvice": null,
          "followUpQuestions": [],
          "redFlags": []
        }
        """;

    private static string? ExtractClaudeText(string raw)
    {
        using var doc = JsonDocument.Parse(raw);
        if (!doc.RootElement.TryGetProperty("content", out var content) ||
            content.ValueKind != JsonValueKind.Array)
        {
            return null;
        }

        foreach (var item in content.EnumerateArray())
        {
            if (item.TryGetProperty("text", out var text) &&
                text.ValueKind == JsonValueKind.String)
            {
                return text.GetString();
            }
        }

        return null;
    }

    private static string RemoveJsonFences(string value)
    {
        var trimmed = value.Trim();
        if (!trimmed.StartsWith("```", StringComparison.Ordinal))
        {
            return trimmed;
        }

        var firstNewLine = trimmed.IndexOf('\n');
        if (firstNewLine >= 0)
        {
            trimmed = trimmed[(firstNewLine + 1)..];
        }

        var closingFence = trimmed.LastIndexOf("```", StringComparison.Ordinal);
        if (closingFence >= 0)
        {
            trimmed = trimmed[..closingFence];
        }

        return trimmed.Trim();
    }

    private static string? ExtractFirstJsonObject(string value)
    {
        var start = value.IndexOf('{');
        if (start < 0)
        {
            return null;
        }

        var depth = 0;
        var inString = false;
        var escaped = false;
        for (var i = start; i < value.Length; i++)
        {
            var ch = value[i];
            if (inString)
            {
                if (escaped)
                {
                    escaped = false;
                }
                else if (ch == '\\')
                {
                    escaped = true;
                }
                else if (ch == '"')
                {
                    inString = false;
                }

                continue;
            }

            if (ch == '"')
            {
                inString = true;
            }
            else if (ch == '{')
            {
                depth++;
            }
            else if (ch == '}')
            {
                depth--;
                if (depth == 0)
                {
                    return value[start..(i + 1)];
                }
            }
        }

        return null;
    }

    private static MedicalChatResponseDto? ToResponse(
        ClaudeMedicalChatPayload? payload)
    {
        if (payload is null ||
            string.IsNullOrWhiteSpace(payload.Reply) ||
            string.IsNullOrWhiteSpace(payload.PrimarySpecialty))
        {
            return null;
        }

        var severity = NormalizeSeverity(payload.Severity);
        if (severity is null)
        {
            return null;
        }

        var specialties = payload.SuggestedSpecialties?
            .Where(s => !string.IsNullOrWhiteSpace(s))
            .Select(s => s.Trim())
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToArray();

        if (specialties is null || specialties.Length == 0)
        {
            specialties = new[] { payload.PrimarySpecialty.Trim() };
        }

        return new MedicalChatResponseDto
        {
            Reply = payload.Reply.Trim(),
            PrimarySpecialty = payload.PrimarySpecialty.Trim(),
            SuggestedSpecialties = specialties,
            Severity = severity,
            EmergencyAdvice = string.IsNullOrWhiteSpace(payload.EmergencyAdvice)
                ? null
                : payload.EmergencyAdvice.Trim(),
            FollowUpQuestions = payload.FollowUpQuestions?
                .Where(q => !string.IsNullOrWhiteSpace(q))
                .Select(q => q.Trim())
                .Take(2)
                .ToArray() ?? Array.Empty<string>(),
            FallbackUsed = false
        };
    }

    private static string? NormalizeSeverity(string? severity)
    {
        var normalized = severity?.Trim().ToLowerInvariant();
        return normalized is "normal" or "moderate" or "critical"
            ? normalized
            : null;
    }

    private sealed class ClaudeMedicalChatPayload
    {
        public string? Reply { get; set; }
        public string? PrimarySpecialty { get; set; }
        public string[]? SuggestedSpecialties { get; set; }
        public string? Severity { get; set; }
        public string? EmergencyAdvice { get; set; }
        public string[]? FollowUpQuestions { get; set; }
    }
}
