using SPFS.Application.DTOs.Doctor;

namespace SPFS.Application.Interfaces;

/// <summary>
/// Aggregates Doctor-only operations: list assigned patients, set diagnosis,
/// view a patient's prescriptions/appointments/responses.
/// </summary>
public interface IDoctorService
{
    Task<DoctorProfileDto> GetMyProfileAsync(string doctorUserId);
    Task<IReadOnlyList<DoctorPatientSummaryDto>> GetMyPatientsAsync(string doctorUserId);
    Task<DoctorPatientSummaryDto> GetPatientAsync(string doctorUserId, int patientId);
    Task SetConditionLevelAsync(string doctorUserId, SetConditionLevelCommand command);
}
