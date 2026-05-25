using SPFS.Application.DTOs.Auth;

namespace SPFS.Application.Interfaces;

public interface IAuthService
{
    Task<AuthResponseDto> LoginAsync(LoginRequestDto request);
    Task ChangePasswordAsync(string userId, ChangePasswordDto dto);
}
