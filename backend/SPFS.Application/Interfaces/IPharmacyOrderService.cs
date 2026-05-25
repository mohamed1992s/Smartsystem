using SPFS.Application.DTOs.Pharmacy;
using SPFS.Domain.Enums;

namespace SPFS.Application.Interfaces;

public interface IPharmacyOrderService
{
    Task<int> CreateOrderAsync(string callerUserId, CreatePharmacyOrderRequest request);
    Task<int> CreateOrderFromPrescriptionAsync(string callerUserId, int prescriptionId);
    Task<PharmacyOrderDto> GetOrderByIdAsync(string callerUserId, int orderId);
    Task<IReadOnlyList<PharmacyOrderDto>> GetPatientOrdersAsync(string callerUserId, int patientId);
    Task<IReadOnlyList<PharmacyOrderDto>> GetAllOrdersAsync();
    Task<IReadOnlyList<PharmacyOrderDto>> GetOrdersByStatusAsync(PharmacyOrderStatus status);
    Task<PharmacyOrderDto> UpdateStatusAsync(
        string callerUserId,
        int orderId,
        PharmacyOrderStatus status,
        string? rejectionReason);
    Task CancelOrderAsync(string callerUserId, int orderId);
}
