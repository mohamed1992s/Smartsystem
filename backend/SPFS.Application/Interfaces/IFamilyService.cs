using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Family;
using SPFS.Application.DTOs.Patient;

namespace SPFS.Application.Interfaces;

public interface IFamilyService
{
    /// <summary>Patient profile that this family-account is allowed to read.</summary>
    Task<FamilyPatientViewDto> GetLinkedPatientAsync(string familyUserId);

    /// <summary>All prescriptions belonging to the linked patient.</summary>
    Task<IReadOnlyList<PrescriptionDto>> GetLinkedPatientPrescriptionsAsync(string familyUserId);

    /// <summary>All appointments belonging to the linked patient.</summary>
    Task<IReadOnlyList<AppointmentDto>> GetLinkedPatientAppointmentsAsync(string familyUserId);

    /// <summary>History of patient health-status responses for the linked patient.</summary>
    Task<IReadOnlyList<PatientResponseHistoryDto>> GetLinkedPatientResponsesAsync(
        string familyUserId, int take = 100);

    /// <summary>
    /// Family member submits a health-status response on behalf of the linked
    /// patient. Same escalation logic as a patient-submitted response.
    /// </summary>
    Task SubmitPatientStatusAsync(string familyUserId, SubmitPatientResponseCommand command);
}
