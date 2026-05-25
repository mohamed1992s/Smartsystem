using SPFS.Application.DTOs.MedicalChat;

namespace SPFS.Application.Interfaces;

public interface IMedicalChatbotService
{
    Task<int> CreateSessionAsync(
        string patientUserId,
        CreateMedicalChatSessionRequest request,
        CancellationToken ct = default);

    Task<IReadOnlyList<MedicalChatSessionDto>> GetSessionsAsync(
        string patientUserId,
        CancellationToken ct = default);

    Task<MedicalChatSessionDetailsDto> GetSessionAsync(
        string patientUserId,
        int sessionId,
        CancellationToken ct = default);

    Task<MedicalChatResponseDto> SendMessageAsync(
        string patientUserId,
        int sessionId,
        SendMedicalChatMessageRequest request,
        CancellationToken ct = default);

    MedicalChatDebugConfigDto GetDebugConfig();

    Task<MedicalChatDebugTestResponseDto> DebugAnalyzeAsync(
        string message,
        CancellationToken ct = default);
}
