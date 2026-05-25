using SPFS.Application.DTOs.Records;

namespace SPFS.Application.Interfaces;

public interface IRecordsService
{
    Task<IReadOnlyList<MedicalHistoryRecordDto>> GetMedicalHistoryAsync(string patientUserId);
    Task<MedicalHistoryRecordDto> GetMedicalHistoryByIdAsync(string patientUserId, int id);

    Task<IReadOnlyList<LabResultDto>> GetLabResultsAsync(string patientUserId);
    Task<LabResultDto> GetLabResultByIdAsync(string patientUserId, int id);

    Task<IReadOnlyList<MedicationRecordDto>> GetMedicationsAsync(string patientUserId);
    Task<MedicationRecordDto> GetMedicationByIdAsync(string patientUserId, int id);

    Task<IReadOnlyList<AllergyRecordDto>> GetAllergiesAsync(string patientUserId);
    Task<AllergyRecordDto> GetAllergyByIdAsync(string patientUserId, int id);

    Task<IReadOnlyList<VitalSignRecordDto>> GetVitalSignsAsync(string patientUserId);
    Task<VitalSignRecordDto> GetVitalSignByIdAsync(string patientUserId, int id);

    Task<IReadOnlyList<PatientDocumentDto>> GetDocumentsAsync(string patientUserId);
    Task<PatientDocumentDto> GetDocumentByIdAsync(string patientUserId, int id);
    Task<PatientDocumentDownloadDto> GetDocumentDownloadAsync(string patientUserId, int id);
}
