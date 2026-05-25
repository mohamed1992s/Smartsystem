using SPFS.Application.DTOs.FollowUpModule;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;

namespace SPFS.Infrastructure.Services.FollowUpModule;

/// <summary>
/// Rule-based scoring engine.
///
/// Status:
///   Good       → 0
///   NotGood    → 2
///   Emergency  → 5  (always Critical)
///
/// Built-in question codes (single-symbol):
///   fever               Yes=2 / No=0
///   pain                Yes=3 / No=0
///   medication_taken    Yes=0 / No=1   (negative answer scores)
///   need_help           Yes=3 / No=0
/// Custom questions      Yes=1 / No=0
///
/// Bands:
///   0-2 → Stable
///   3-5 → Moderate
///   6+  → Critical
///
/// Hard override: an Emergency status forces Critical regardless of total.
/// </summary>
public class RiskScoringService : IRiskScoringService
{
    public (int Score, RiskLevel Level) Score(
        SubmitFollowUpResponseCommand cmd,
        IReadOnlyDictionary<int, string> questionCodesById)
    {
        int total = cmd.Status switch
        {
            PatientResponseStatus.Good => 0,
            PatientResponseStatus.NotGood => 2,
            PatientResponseStatus.Emergency => 5,
            _ => 0
        };

        foreach (var a in cmd.Answers)
        {
            // Prefer the canonical code stored on the question; fall back to
            // whatever code the client sent (defensive).
            var code = questionCodesById.TryGetValue(a.FollowUpQuestionId, out var c) && !string.IsNullOrWhiteSpace(c)
                ? c
                : a.QuestionCode;

            var pts = ScorePoints(code, a.Answer);
            total += pts;
        }

        var level = cmd.Status == PatientResponseStatus.Emergency
            ? RiskLevel.Critical
            : total switch
            {
                <= 2 => RiskLevel.Stable,
                <= 5 => RiskLevel.Moderate,
                _    => RiskLevel.Critical
            };

        return (total, level);
    }

    public static int ScorePoints(string code, YesNo answer)
    {
        // normalise
        code = (code ?? string.Empty).Trim().ToLowerInvariant();

        return (code, answer) switch
        {
            ("fever", YesNo.Yes)            => 2,
            ("pain", YesNo.Yes)             => 3,
            ("medication_taken", YesNo.No)  => 1,   // skipping meds is the risky case
            ("medication_taken", YesNo.Yes) => 0,
            ("need_help", YesNo.Yes)        => 3,
            // Any other custom yes/no question
            (_, YesNo.Yes) => 1,
            _              => 0
        };
    }
}
