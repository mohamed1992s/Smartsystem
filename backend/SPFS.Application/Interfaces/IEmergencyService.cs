using SPFS.Application.DTOs.Emergency;

namespace SPFS.Application.Interfaces;

/// <summary>
/// Coordinates the emergency workflow:
///  1. Notify hospital dashboard (ServiceManagement users + assigned doctor)
///  2. Notify all linked family members
///  3. Mark the patient as Critical and persist Emergency + audit rows
/// </summary>
public interface IEmergencyService
{
    Task<EmergencyDto> TriggerAsync(
        string patientUserId,
        TriggerEmergencyCommand command,
        CancellationToken ct = default);

    Task<IReadOnlyList<EmergencyDto>> GetActiveForStaffAsync(
        string userId,
        CancellationToken ct = default);

    Task<EmergencyDto> AcknowledgeAsync(
        string staffUserId,
        Guid emergencyId,
        CancellationToken ct = default);

    Task<EmergencyDto> ResolveAsync(
        string staffUserId,
        Guid emergencyId,
        ResolveEmergencyCommand command,
        CancellationToken ct = default);

    Task<IReadOnlyList<EmergencyLogDto>> GetLogsAsync(
        Guid emergencyId,
        CancellationToken ct = default);

    Task RaiseAsync(int patientId, string reason, CancellationToken ct = default);
}
