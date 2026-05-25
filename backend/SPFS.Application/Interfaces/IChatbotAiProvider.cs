using SPFS.Application.DTOs.MedicalChat;

namespace SPFS.Application.Interfaces;

public interface IChatbotAiProvider
{
    Task<MedicalChatProviderResult> AnalyzeAsync(
        string patientMessage,
        string emergencyPhoneNumber,
        CancellationToken ct = default);
}
