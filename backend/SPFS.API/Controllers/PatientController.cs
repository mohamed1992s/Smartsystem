using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Doctor;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

/// <summary>
/// Patient self-service surface:
///   • 📅 BOOK APPOINTMENTS (list doctors + book)
///   • 🔔 RECEIVE NOTIFICATIONS (read feed, mark-as-read)
///   • 🧠 HEALTH STATUS RESPONSE (Good / NotGood / Emergency)
///   • 📂 PATIENT PROFILE (profile, prescriptions, medication schedule, history)
/// </summary>
[ApiController]
[Route("api/patient")]
[Authorize]
public class PatientController : ControllerBase
{
    private readonly IPatientFollowUpService _followUp;
    private readonly IPatientService _patient;
    private readonly IAppointmentService _appointments;
    private readonly IPrescriptionService _prescriptions;

    public PatientController(
        IPatientFollowUpService followUp,
        IPatientService patient,
        IAppointmentService appointments,
        IPrescriptionService prescriptions)
    {
        _followUp = followUp;
        _patient = patient;
        _appointments = appointments;
        _prescriptions = prescriptions;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    // ─────────────────────────── 🧠 HEALTH STATUS ───────────────────────────

    /// <summary>Patient submits how they feel ("Good / NotGood / Emergency").</summary>
    [HttpPost("response")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> SubmitResponse([FromBody] SubmitPatientResponseCommand command)
    {
        await _followUp.SubmitResponseAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { }, "Response recorded."));
    }

    /// <summary>History of every health-status response submitted by this patient.</summary>
    [HttpGet("responses")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PatientResponseHistoryDto>>), 200)]
    public async Task<IActionResult> MyResponses([FromQuery] int take = 100)
    {
        var data = await _patient.GetMyResponsesAsync(UserId, take);
        return Ok(ApiResponse<IReadOnlyList<PatientResponseHistoryDto>>.Ok(data));
    }

    // ─────────────────────────── 🔔 NOTIFICATIONS ───────────────────────────

    /// <summary>List in-app notifications for the current user (any role).</summary>
    [HttpGet("notifications")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<NotificationDto>>), 200)]
    public async Task<IActionResult> MyNotifications([FromQuery] int take = 50)
    {
        var data = await _followUp.GetMyNotificationsAsync(UserId, take);
        return Ok(ApiResponse<IReadOnlyList<NotificationDto>>.Ok(data));
    }

    [HttpPost("notifications/{notificationId:long}/read")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> MarkRead(long notificationId)
    {
        await _followUp.MarkNotificationReadAsync(UserId, notificationId);
        return Ok(ApiResponse<object>.Ok(new { }, "Notification marked as read."));
    }

    // ─────────────────────────── 📂 PROFILE ─────────────────────────────────

    /// <summary>Aggregated profile of the currently logged-in patient.</summary>
    [HttpGet("profile")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<PatientProfileDto>), 200)]
    public async Task<IActionResult> MyProfile()
    {
        var data = await _patient.GetMyProfileAsync(UserId);
        return Ok(ApiResponse<PatientProfileDto>.Ok(data));
    }

    /// <summary>The patient's prescriptions (history of "Roshata").</summary>
    [HttpGet("prescriptions")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PrescriptionDto>>), 200)]
    public async Task<IActionResult> MyPrescriptions()
    {
        var data = await _prescriptions.GetMyPrescriptionsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<PrescriptionDto>>.Ok(data));
    }

    /// <summary>
    /// Upcoming medication doses for the patient between [from, to] in UTC.
    /// Defaults to today → +7d.
    /// </summary>
    [HttpGet("medication-schedule")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicationScheduleItemDto>>), 200)]
    public async Task<IActionResult> MedicationSchedule(
        [FromQuery] DateTime? from = null, [FromQuery] DateTime? to = null)
    {
        var data = await _patient.GetMyMedicationScheduleAsync(UserId, from, to);
        return Ok(ApiResponse<IReadOnlyList<MedicationScheduleItemDto>>.Ok(data));
    }

    // ─────────────────────────── 📅 APPOINTMENTS ────────────────────────────

    /// <summary>List of every active doctor the patient can book with.</summary>
    [HttpGet("doctors")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<DoctorListItemDto>>), 200)]
    public async Task<IActionResult> AvailableDoctors([FromQuery] string? specialty = null)
    {
        var data = await _patient.GetAvailableDoctorsAsync(specialty);
        return Ok(ApiResponse<IReadOnlyList<DoctorListItemDto>>.Ok(data));
    }

    /// <summary>Patient-initiated appointment booking.</summary>
    [HttpPost("appointments")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> BookAppointment([FromBody] BookAppointmentCommand command)
    {
        var id = await _appointments.BookByPatientAsync(UserId, command);
        return Ok(ApiResponse<object>.Ok(new { appointmentId = id }, "Appointment booked."));
    }

    /// <summary>The patient's own appointments (past + upcoming).</summary>
    [HttpGet("appointments")]
    [Authorize(Roles = RoleNames.Patient)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AppointmentDto>>), 200)]
    public async Task<IActionResult> MyAppointments()
    {
        var data = await _appointments.GetForPatientAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<AppointmentDto>>.Ok(data));
    }
}
