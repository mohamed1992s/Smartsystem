using SPFS.Application.DTOs.BloodBank;

namespace SPFS.Application.Interfaces;

public interface IBloodBankService
{
    Task<IReadOnlyList<BloodInventoryDto>> GetInventoryAsync(CancellationToken ct = default);
    Task<BloodInventoryDto> GetInventoryByTypeAsync(string bloodType, CancellationToken ct = default);
    Task<IReadOnlyList<BloodInventoryDto>> GetLowStockAsync(CancellationToken ct = default);
    Task<BloodInventoryDto> AdjustInventoryAsync(
        AdjustBloodInventoryRequest request,
        string? userId,
        CancellationToken ct = default);

    Task<IReadOnlyList<BloodDonationDto>> GetDonationsAsync(CancellationToken ct = default);
    Task<BloodDonationDto> GetDonationAsync(int id, CancellationToken ct = default);
    Task<BloodDonationDto> CreateDonationAsync(
        CreateBloodDonationRequest request,
        string? userId,
        CancellationToken ct = default);

    Task<BloodRequestDto> CreateRequestAsync(
        CreateBloodRequestRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<BloodRequestDto>> GetMyRequestsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<BloodRequestDto>> GetAllRequestsAsync(CancellationToken ct = default);

    Task<BloodRequestDto> GetRequestAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<BloodRequestDto> UpdateRequestStatusAsync(
        int id,
        UpdateBloodRequestStatusRequest request,
        string callerUserId,
        CancellationToken ct = default);

    Task<BloodRequestDto> CancelRequestAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);
}
