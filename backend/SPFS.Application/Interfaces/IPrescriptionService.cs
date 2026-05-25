using SPFS.Application.DTOs.Doctor;

namespace SPFS.Application.Interfaces;

public interface IPrescriptionService
{
    /// <summary>Doctor creates a prescription. Returns the new PrescriptionId.</summary>
    Task<int> CreateAsync(string doctorUserId, CreatePrescriptionCommand command);

    Task<PrescriptionDto> GetByIdAsync(string callerUserId, int prescriptionId);
    Task<IReadOnlyList<PrescriptionDto>> GetForPatientAsync(string callerUserId, int patientId);
    Task<IReadOnlyList<PrescriptionDto>> GetMyPrescriptionsAsync(string patientUserId);
}
