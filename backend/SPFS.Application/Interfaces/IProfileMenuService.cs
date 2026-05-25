using SPFS.Application.DTOs.Profile;

namespace SPFS.Application.Interfaces;

public interface IProfileMenuService
{
    Task<ProfileDto> GetProfileAsync(string userId);
    Task<ProfileDto> UpdateProfileAsync(string userId, UpdateProfileRequest request);
    Task<AvatarUploadDto> UpdateAvatarAsync(string userId, string avatarUrl);

    Task<IReadOnlyList<PaymentMethodDto>> GetPaymentMethodsAsync(string userId);
    Task<PaymentMethodDto> AddPaymentMethodAsync(string userId, CreatePaymentMethodRequest request);
    Task DeletePaymentMethodAsync(string userId, int id);
    Task SetDefaultPaymentMethodAsync(string userId, int id);

    Task<IReadOnlyList<SupportTicketDto>> GetSupportTicketsAsync(string userId);
    Task<SupportTicketDto> CreateSupportTicketAsync(string userId, CreateSupportTicketRequest request);
}
