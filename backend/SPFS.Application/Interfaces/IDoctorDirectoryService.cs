using SPFS.Application.DTOs.Doctor;

namespace SPFS.Application.Interfaces;

public interface IDoctorDirectoryService
{
    Task<DoctorSpecialtiesResponseDto> GetSpecialtiesAsync(
        CancellationToken cancellationToken = default);

    Task<DoctorsResponseDto> GetDoctorsAsync(
        string? specialty = null,
        CancellationToken cancellationToken = default);
}
