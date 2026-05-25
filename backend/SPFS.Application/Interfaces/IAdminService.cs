using SPFS.Application.DTOs.Admin;

namespace SPFS.Application.Interfaces;

public interface IAdminService
{
    Task<int> CreateDoctorAsync(CreateDoctorDto dto);
    Task<int> CreatePatientAsync(CreatePatientDto dto);
    Task<int> CreateFamilyMemberAsync(CreateFamilyMemberDto dto);
}
