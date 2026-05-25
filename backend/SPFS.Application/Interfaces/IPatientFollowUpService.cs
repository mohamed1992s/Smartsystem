using SPFS.Application.DTOs.Patient;
using SPFS.Domain.Enums;

namespace SPFS.Application.Interfaces;

/// <summary>
/// Patient self-service operations: read notifications, submit a response
/// to a follow-up ("Good / Not Good / Emergency").
/// </summary>
public interface IPatientFollowUpService
{
    Task SubmitResponseAsync(string patientUserId, SubmitPatientResponseCommand command);

    /// <summary>
    /// Internal entry-point used when a non-patient (Family) submits a
    /// response on behalf of a specific patient. Applies the same
    /// escalation rules (Emergency → alert; ≥3 NotGood / 7d → alert).
    /// </summary>
    Task SubmitResponseForPatientAsync(int patientId, SubmitPatientResponseCommand command);

    Task<IReadOnlyList<NotificationDto>> GetMyNotificationsAsync(string userId, int take = 50);
    Task MarkNotificationReadAsync(string userId, long notificationId);
    Task MarkAllNotificationsReadAsync(string userId);
}

/// <summary>
/// The cadence engine. Decides the next follow-up time and processes the queue.
/// </summary>
public interface IFollowUpScheduler
{
    /// <summary>Returns the cadence in days for a given condition level.</summary>
    int GetIntervalDays(ConditionLevel level);

    /// <summary>Recomputes <c>NextFollowUpAt</c> for the patient.</summary>
    Task RescheduleAsync(int patientId, CancellationToken ct = default);

    /// <summary>Sends "How are you feeling today?" to every patient whose follow-up is due.</summary>
    Task<int> ProcessDueFollowUpsAsync(CancellationToken ct = default);
}
