using SPFS.Application.DTOs.Patient;

namespace SPFS.Application.Interfaces;

/// <summary>
/// Patient profile + dashboard reads (doctors list, profile, medication
/// schedule, history of responses). Booking lives on
/// <see cref="IAppointmentService.BookByPatientAsync"/>.
/// </summary>
public interface IPatientService
{
    /// <summary>List of every active doctor the patient can pick when booking.</summary>
    Task<IReadOnlyList<DoctorListItemDto>> GetAvailableDoctorsAsync(string? specialty = null);

    /// <summary>Aggregated profile for the currently logged-in patient.</summary>
    Task<PatientProfileDto> GetMyProfileAsync(string patientUserId);

    /// <summary>Returns the patient's medication doses in [from, to] (UTC).</summary>
    Task<IReadOnlyList<MedicationScheduleItemDto>> GetMyMedicationScheduleAsync(
        string patientUserId, DateTime? from = null, DateTime? to = null);

    /// <summary>History of every status response submitted by/for this patient.</summary>
    Task<IReadOnlyList<PatientResponseHistoryDto>> GetMyResponsesAsync(
        string patientUserId, int take = 100);
}
