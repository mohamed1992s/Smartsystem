using System.Text.RegularExpressions;
using SPFS.Application.DTOs.MedicalChat;

namespace SPFS.Infrastructure.Services.MedicalChat;

internal static partial class MedicalChatFallbackAnalyzer
{
    private const string Normal = "normal";
    private const string Moderate = "moderate";
    private const string Critical = "critical";
    private const string InternalMedicine = "Internal Medicine";
    private const string EmergencyMedicine = "Emergency Medicine";

    private static readonly string[] CriticalKeywords =
    {
        "ألم شديد في الصدر",
        "الم شديد في الصدر",
        "وجع صدر",
        "ألم صدر",
        "الم صدر",
        "ضيق تنفس",
        "صعوبة في التنفس",
        "إغماء",
        "اغماء",
        "نزيف شديد",
        "تشنج",
        "ضعف مفاجئ",
        "صعوبة في الكلام",
        "chest pain",
        "severe chest pain",
        "shortness of breath",
        "difficulty breathing",
        "fainting",
        "severe bleeding",
        "seizure",
        "sudden weakness",
        "difficulty speaking"
    };

    private static readonly string[] ModerateKeywords =
    {
        "حمى",
        "سخونية",
        "حرارة",
        "قيء مستمر",
        "ترجيع مستمر",
        "استفراغ مستمر",
        "صداع شديد",
        "دوخة شديدة",
        "ألم شديد بالبطن",
        "الم شديد بالبطن",
        "ألم شديد في البطن",
        "الم شديد في البطن",
        "ألم شديد بالمعدة",
        "الم شديد بالمعدة",
        "يزداد",
        "مستمر",
        "fever for several days",
        "persistent vomiting",
        "severe headache",
        "severe abdominal pain",
        "worsening after surgery",
        "persistent"
    };

    private static readonly string[] MildKeywords =
    {
        "خفيف",
        "خفيفة",
        "بسيط",
        "بسيطة",
        "mild",
        "minor",
        "simple"
    };

    private static readonly SpecialtyRule[] SpecialtyRules =
    {
        new("Cardiology", new[]
        {
            "chest", "heart", "palpitation",
            "صدر", "قلب", "خفقان"
        }),
        new("Gastroenterology", new[]
        {
            "stomach", "abdominal", "abdomen",
            "معدة", "بطن"
        }),
        new("Neurology", new[]
        {
            "headache", "dizziness",
            "صداع", "دوخة"
        }),
        new("Dermatology", new[]
        {
            "skin", "rash", "itching",
            "جلد", "حكة", "طفح"
        }),
        new("Dentistry", new[]
        {
            "tooth", "dental", "teeth",
            "أسنان", "اسنان", "سن", "ضرس"
        }),
        new("Ophthalmology", new[]
        {
            "eye", "vision",
            "عين", "رؤية", "روية", "نظر"
        }),
        new("ENT", new[]
        {
            "ear", "nose", "throat",
            "أذن", "اذن", "أنف", "انف", "حلق"
        }),
        new("Pediatrics", new[]
        {
            "child", "baby", "infant",
            "طفل", "رضيع"
        }),
        new("Orthopedics", new[]
        {
            "bone", "joint",
            "عظام", "مفاصل"
        })
    };

    public static MedicalChatResponseDto Analyze(
        string patientMessage,
        string emergencyPhoneNumber,
        string? fallbackReason = null)
    {
        var normalized = Normalize(patientMessage);
        var isArabic = ArabicRegex().IsMatch(patientMessage);
        var severity = ClassifySeverity(normalized);
        var matchedSpecialties = DetectSpecialties(normalized);
        var primarySpecialty = ChoosePrimarySpecialty(severity, matchedSpecialties);
        var suggestedSpecialties = BuildSuggestedSpecialties(severity, matchedSpecialties, primarySpecialty);
        var emergencyAdvice = severity == Critical
            ? BuildEmergencyAdvice(isArabic, emergencyPhoneNumber)
            : null;

        return new MedicalChatResponseDto
        {
            Reply = BuildReply(isArabic, severity, primarySpecialty, emergencyAdvice),
            PrimarySpecialty = primarySpecialty,
            SuggestedSpecialties = suggestedSpecialties,
            Severity = severity,
            EmergencyAdvice = emergencyAdvice,
            FollowUpQuestions = severity == Critical
                ? Array.Empty<string>()
                : BuildFollowUpQuestions(isArabic, normalized, matchedSpecialties),
            AmbulanceNumber = severity == Critical ? emergencyPhoneNumber : null,
            FallbackUsed = true,
            FallbackReason = fallbackReason
        };
    }

    private static string ClassifySeverity(string normalized)
    {
        if (ContainsAny(normalized, CriticalKeywords))
        {
            return Critical;
        }

        if (ContainsAny(normalized, MildKeywords))
        {
            return Normal;
        }

        return ContainsAny(normalized, ModerateKeywords) ? Moderate : Normal;
    }

    private static IReadOnlyList<string> DetectSpecialties(string normalized)
    {
        var matches = new List<string>();
        foreach (var rule in SpecialtyRules)
        {
            if (ContainsAny(normalized, rule.Keywords))
            {
                matches.Add(rule.Specialty);
            }
        }

        return matches.Count == 0
            ? new[] { InternalMedicine }
            : matches.Distinct(StringComparer.OrdinalIgnoreCase).ToArray();
    }

    private static string ChoosePrimarySpecialty(
        string severity,
        IReadOnlyList<string> matchedSpecialties)
    {
        if (severity == Critical)
        {
            return EmergencyMedicine;
        }

        return matchedSpecialties.Count > 1
            ? InternalMedicine
            : matchedSpecialties[0];
    }

    private static IReadOnlyList<string> BuildSuggestedSpecialties(
        string severity,
        IReadOnlyList<string> matchedSpecialties,
        string primarySpecialty)
    {
        var specialties = new List<string> { primarySpecialty };

        if (severity == Critical)
        {
            AddIfMissing(specialties, EmergencyMedicine);
        }

        if (primarySpecialty == InternalMedicine)
        {
            AddIfMissing(specialties, InternalMedicine);
        }

        foreach (var specialty in matchedSpecialties)
        {
            AddIfMissing(specialties, specialty);
        }

        return specialties;
    }

    private static IReadOnlyList<string> BuildFollowUpQuestions(
        bool isArabic,
        string normalized,
        IReadOnlyList<string> matchedSpecialties)
    {
        var questions = new List<string>();
        var hasGastro = matchedSpecialties.Contains("Gastroenterology");
        var hasNeuro = matchedSpecialties.Contains("Neurology");

        if (isArabic)
        {
            if (hasGastro || ContainsAny(normalized, new[] { "معدة", "بطن" }))
            {
                questions.Add("هل الألم مستمر أو يزداد مع الوقت؟");
            }

            if (hasNeuro || ContainsAny(normalized, new[] { "صداع", "دوخة" }))
            {
                questions.Add("هل يوجد قيء متكرر أو زغللة في النظر؟");
            }

            if (questions.Count == 0)
            {
                questions.Add("منذ متى بدأت الأعراض؟");
            }
        }
        else
        {
            if (hasGastro || ContainsAny(normalized, new[] { "stomach", "abdominal" }))
            {
                questions.Add("Is the pain persistent or getting worse?");
            }

            if (hasNeuro || ContainsAny(normalized, new[] { "headache", "dizziness" }))
            {
                questions.Add("Do you also have repeated vomiting or vision changes?");
            }

            if (questions.Count == 0)
            {
                questions.Add("When did the symptoms start?");
            }
        }

        return questions.Take(2).ToArray();
    }

    private static string BuildReply(
        bool isArabic,
        string severity,
        string specialty,
        string? emergencyAdvice)
    {
        if (isArabic)
        {
            return severity switch
            {
                Critical => $"{emergencyAdvice} هذا ليس تشخيصًا نهائيًا، لكن يجب التعامل مع الأعراض كحالة عاجلة. التخصص الأنسب الآن: {specialty}.",
                Moderate => $"الأعراض التي ذكرتها تحتاج تقييمًا طبيًا قريبًا، خصوصًا إذا كانت مستمرة أو تزداد. التخصص المقترح: {specialty}. هذا ليس تشخيصًا نهائيًا ولا يغني عن استشارة الطبيب.",
                _ => $"الأعراض تبدو غالبًا غير طارئة حسب الوصف الحالي. يمكنك الراحة، شرب سوائل كافية، ومراقبة الأعراض. التخصص المقترح عند الحاجة: {specialty}. هذا ليس تشخيصًا نهائيًا."
            };
        }

        return severity switch
        {
            Critical => $"{emergencyAdvice} This is not a final diagnosis, but these symptoms should be treated as urgent. Suggested specialty now: {specialty}.",
            Moderate => $"Your symptoms should be checked by a doctor soon, especially if they persist or worsen. Suggested specialty: {specialty}. This is not a final diagnosis.",
            _ => $"Your symptoms do not sound like an emergency from the current description. Rest, stay hydrated, and monitor your symptoms. Suggested specialty if needed: {specialty}. This is not a final diagnosis."
        };
    }

    private static string BuildEmergencyAdvice(bool isArabic, string emergencyPhoneNumber)
    {
        return isArabic
            ? $"هذه الأعراض قد تكون طارئة. اتصل بالإسعاف فورًا على {emergencyPhoneNumber} أو اذهب إلى أقرب طوارئ."
            : $"These symptoms may be an emergency. Call an ambulance immediately at {emergencyPhoneNumber} or go to the nearest emergency department.";
    }

    private static void AddIfMissing(List<string> specialties, string specialty)
    {
        if (!specialties.Contains(specialty, StringComparer.OrdinalIgnoreCase))
        {
            specialties.Add(specialty);
        }
    }

    private static bool ContainsAny(string normalized, IEnumerable<string> keywords)
    {
        foreach (var keyword in keywords)
        {
            if (normalized.Contains(Normalize(keyword), StringComparison.Ordinal))
            {
                return true;
            }
        }

        return false;
    }

    private static string Normalize(string value)
    {
        var normalized = value.Trim().ToLowerInvariant();
        normalized = ArabicDiacriticsRegex().Replace(normalized, string.Empty);
        normalized = normalized
            .Replace('أ', 'ا')
            .Replace('إ', 'ا')
            .Replace('آ', 'ا')
            .Replace('ى', 'ي')
            .Replace('ؤ', 'و')
            .Replace('ئ', 'ي')
            .Replace('ة', 'ه');
        normalized = NonWordRegex().Replace(normalized, " ");
        normalized = WhitespaceRegex().Replace(normalized, " ");
        return normalized.Trim();
    }

    private sealed record SpecialtyRule(string Specialty, string[] Keywords);

    [GeneratedRegex("[\\u0600-\\u06FF]")]
    private static partial Regex ArabicRegex();

    [GeneratedRegex("[\\u064B-\\u065F\\u0670\\u0640]")]
    private static partial Regex ArabicDiacriticsRegex();

    [GeneratedRegex("[^\\p{L}\\p{N}\\s]")]
    private static partial Regex NonWordRegex();

    [GeneratedRegex("\\s+")]
    private static partial Regex WhitespaceRegex();
}
