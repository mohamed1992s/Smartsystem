using SPFS.Application.DTOs.CriticalCare;
using SPFS.Domain.Enums;

namespace SPFS.Application.Interfaces;

public interface ICriticalCareService
{
    Task<IReadOnlyList<IcuRoomDto>> GetIcuRoomsAsync(CancellationToken ct = default);
    Task<IReadOnlyList<IcuRoomDto>> GetAvailableIcuRoomsAsync(CancellationToken ct = default);
    Task<IcuRoomDto> GetIcuRoomAsync(int id, CancellationToken ct = default);
    Task<IcuRoomDto> CreateIcuRoomAsync(CreateIcuRoomRequest request, CancellationToken ct = default);
    Task<IcuRoomDto> UpdateIcuRoomAsync(int id, UpdateIcuRoomRequest request, CancellationToken ct = default);
    Task<IcuRoomDto> UpdateIcuRoomStatusAsync(int id, CriticalCareResourceStatus status, CancellationToken ct = default);

    Task<IcuBookingDto> CreateIcuBookingAsync(
        CreateIcuBookingRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<IcuBookingDto>> GetMyIcuBookingsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<IcuBookingDto>> GetAllIcuBookingsAsync(CancellationToken ct = default);

    Task<IcuBookingDto> GetIcuBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IcuBookingDto> UpdateIcuBookingStatusAsync(
        int id,
        UpdateIcuBookingStatusRequest request,
        CancellationToken ct = default);

    Task<IcuBookingDto> CancelIcuBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<NeonatalIncubatorDto>> GetIncubatorsAsync(CancellationToken ct = default);
    Task<IReadOnlyList<NeonatalIncubatorDto>> GetAvailableIncubatorsAsync(CancellationToken ct = default);
    Task<NeonatalIncubatorDto> GetIncubatorAsync(int id, CancellationToken ct = default);
    Task<NeonatalIncubatorDto> CreateIncubatorAsync(CreateIncubatorRequest request, CancellationToken ct = default);
    Task<NeonatalIncubatorDto> UpdateIncubatorAsync(int id, UpdateIncubatorRequest request, CancellationToken ct = default);
    Task<NeonatalIncubatorDto> UpdateIncubatorStatusAsync(int id, CriticalCareResourceStatus status, CancellationToken ct = default);

    Task<IncubatorBookingDto> CreateIncubatorBookingAsync(
        CreateIncubatorBookingRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<IncubatorBookingDto>> GetMyIncubatorBookingsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IReadOnlyList<IncubatorBookingDto>> GetAllIncubatorBookingsAsync(CancellationToken ct = default);

    Task<IncubatorBookingDto> GetIncubatorBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);

    Task<IncubatorBookingDto> UpdateIncubatorBookingStatusAsync(
        int id,
        UpdateIncubatorBookingStatusRequest request,
        CancellationToken ct = default);

    Task<IncubatorBookingDto> CancelIncubatorBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default);
}
