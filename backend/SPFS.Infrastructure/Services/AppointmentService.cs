using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class AppointmentService : IAppointmentService
{
    private readonly AppDbContext _db;
    private readonly INotificationSender _notifications;

    public AppointmentService(AppDbContext db, INotificationSender notifications)
    {
        _db = db;
        _notifications = notifications;
    }

    public async Task<int> CreateAsync(string doctorUserId, CreateAppointmentCommand command)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == doctorUserId)
            ?? throw new ForbiddenException("Caller is not a registered doctor.");

        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == command.PatientId)
            ?? throw new NotFoundException($"Patient #{command.PatientId} not found.");

        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("This patient is not assigned to you.");

        if (command.ScheduledAt <= DateTime.UtcNow)
            throw new AppException("Appointment time must be in the future.");

        var appointment = new Appointment
        {
            DoctorId = doctor.DoctorId,
            PatientId = patient.PatientId,
            ScheduledAt = command.ScheduledAt,
            Notes = command.Notes,
            Status = AppointmentStatus.Scheduled
        };

        _db.Appointments.Add(appointment);
        await _db.SaveChangesAsync();

        // Notify the patient about the new appointment.
        await _notifications.SendAsync(
            patient.UserId,
            NotificationType.AppointmentReminder,
            "New appointment scheduled",
            $"Your doctor scheduled an appointment on {appointment.ScheduledAt:u}.",
            payloadJson: $"{{\"appointmentId\":{appointment.AppointmentId}}}");

        return appointment.AppointmentId;
    }

    public async Task<int> BookByPatientAsync(string patientUserId, BookAppointmentCommand command)
    {
        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        var doctor = await _db.Doctors
            .Include(d => d.User)
            .FirstOrDefaultAsync(d => d.DoctorId == command.DoctorId)
            ?? throw new NotFoundException($"Doctor #{command.DoctorId} not found.");

        if (doctor.User != null && !doctor.User.IsActive)
            throw new AppException("Selected doctor is not currently available.");

        if (command.ScheduledAt <= DateTime.UtcNow)
            throw new AppException("Appointment time must be in the future.");

        var appointment = new Appointment
        {
            DoctorId = doctor.DoctorId,
            PatientId = patient.PatientId,
            ScheduledAt = command.ScheduledAt,
            Notes = command.Notes ?? string.Empty,
            Status = AppointmentStatus.Scheduled
        };

        _db.Appointments.Add(appointment);
        await _db.SaveChangesAsync();

        var payload = $"{{\"appointmentId\":{appointment.AppointmentId}}}";

        var doctorName = doctor.User?.FullName ?? "your doctor";
        var patientName = patient.User?.FullName ?? "the patient";

        // Notify the doctor that a patient booked an appointment.
        await _notifications.SendAsync(
            doctor.UserId,
            NotificationType.AppointmentReminder,
            "New appointment booked",
            $"Patient {patientName} booked an appointment on {appointment.ScheduledAt:u}.",
            payloadJson: payload);

        // Confirm to the patient.
        await _notifications.SendAsync(
            patient.UserId,
            NotificationType.AppointmentReminder,
            "Appointment confirmed",
            $"Your appointment with Dr. {doctorName} is scheduled for {appointment.ScheduledAt:u}.",
            payloadJson: payload);

        return appointment.AppointmentId;
    }

    public async Task<IReadOnlyList<AppointmentDto>> GetForDoctorAsync(string doctorUserId)
    {
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == doctorUserId)
            ?? throw new ForbiddenException("Caller is not a registered doctor.");

        return await Query()
            .Where(a => a.DoctorId == doctor.DoctorId)
            .OrderBy(a => a.ScheduledAt)
            .Select(a => Map(a))
            .ToListAsync();
    }

    public async Task<IReadOnlyList<AppointmentDto>> GetForPatientAsync(string patientUserId)
    {
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.UserId == patientUserId)
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        return await Query()
            .Where(a => a.PatientId == patient.PatientId)
            .OrderBy(a => a.ScheduledAt)
            .Select(a => Map(a))
            .ToListAsync();
    }

    public async Task<IReadOnlyList<AppointmentDto>> GetForPatientByIdAsync(string callerUserId, int patientId)
    {
        await EnsureCallerCanReadPatientAsync(callerUserId, patientId);

        return await Query()
            .Where(a => a.PatientId == patientId)
            .OrderBy(a => a.ScheduledAt)
            .Select(a => Map(a))
            .ToListAsync();
    }

    private IQueryable<Appointment> Query() =>
        _db.Appointments
            .AsNoTracking()
            .Include(a => a.Doctor).ThenInclude(d => d.User)
            .Include(a => a.Patient).ThenInclude(p => p.User);

    private async Task EnsureCallerCanReadPatientAsync(string userId, int patientId)
    {
        // Doctor: assigned to that patient.
        var doctor = await _db.Doctors.FirstOrDefaultAsync(d => d.UserId == userId);
        if (doctor != null)
        {
            var owns = await _db.Patients.AnyAsync(p => p.PatientId == patientId && p.DoctorId == doctor.DoctorId);
            if (owns) return;
        }

        // Family: linked to that patient.
        var family = await _db.FamilyMembers.FirstOrDefaultAsync(f => f.UserId == userId);
        if (family != null && family.PatientId == patientId) return;

        // Patient: only their own.
        var patient = await _db.Patients.FirstOrDefaultAsync(p => p.UserId == userId);
        if (patient != null && patient.PatientId == patientId) return;

        throw new ForbiddenException("You are not allowed to read this patient's data.");
    }

    private static AppointmentDto Map(Appointment a) => new()
    {
        AppointmentId = a.AppointmentId,
        DoctorId = a.DoctorId,
        DoctorName = a.Doctor.User.FullName,
        DoctorSpecialization = a.Doctor.Specialization,
        DoctorSpecialty = a.Doctor.Specialization,
        PatientId = a.PatientId,
        PatientName = a.Patient.User.FullName,
        ScheduledAt = a.ScheduledAt,
        Notes = a.Notes,
        Status = a.Status
    };
}
