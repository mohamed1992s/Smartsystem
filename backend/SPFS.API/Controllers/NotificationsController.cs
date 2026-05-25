using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Notifications;
using SPFS.Application.DTOs.Patient;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/notifications")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly IPatientFollowUpService _followUp;
    private readonly IInAppNotificationService _notifications;

    public NotificationsController(IPatientFollowUpService followUp, IInAppNotificationService notifications)
    {
        _followUp = followUp;
        _notifications = notifications;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<NotificationDto>>), 200)]
    public async Task<IActionResult> List([FromQuery] int take = 50)
    {
        var data = await _followUp.GetMyNotificationsAsync(UserId, take);
        return Ok(ApiResponse<IReadOnlyList<NotificationDto>>.Ok(data));
    }

    [HttpGet("unread")]
    [ProducesResponseType(typeof(ApiResponse<InAppNotificationListResponse>), 200)]
    public async Task<IActionResult> Unread([FromQuery] int take = 50, CancellationToken ct = default)
    {
        var data = await _notifications.GetForUserAsync(UserId, unreadOnly: true, take, ct);
        return Ok(ApiResponse<InAppNotificationListResponse>.Ok(data));
    }

    [HttpPatch("{notificationId:long}/read")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> MarkRead(long notificationId)
    {
        await _followUp.MarkNotificationReadAsync(UserId, notificationId);
        return Ok(ApiResponse<object>.Ok(new { }, "Notification marked as read."));
    }

    [HttpPatch("read-all")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> MarkAllRead()
    {
        await _followUp.MarkAllNotificationsReadAsync(UserId);
        return Ok(ApiResponse<object>.Ok(new { }, "Notifications marked as read."));
    }
}
