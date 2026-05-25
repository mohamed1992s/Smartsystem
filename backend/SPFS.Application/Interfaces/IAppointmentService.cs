using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Patient;

namespace SPFS.Application.Interfaces;

public interface IAppointmentService
{
    Task<int> CreateAsync(string doctorUserId, CreateAppointmentCommand command);

    /// <summary>
    /// Patient self-service booking: picks any doctor, future date/time,
    /// optional notes. Notifies both the doctor and the patient.
    /// </summary>
    Task<int> BookByPatientAsync(string patientUserId, BookAppointmentCommand command);

    Task<IReadOnlyList<AppointmentDto>> GetForDoctorAsync(string doctorUserId);
    Task<IReadOnlyList<AppointmentDto>> GetForPatientAsync(string patientUserId);
    Task<IReadOnlyList<AppointmentDto>> GetForPatientByIdAsync(string callerUserId, int patientId);
}
