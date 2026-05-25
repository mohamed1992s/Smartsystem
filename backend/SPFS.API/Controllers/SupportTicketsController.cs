using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Profile;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/support/tickets")]
[Authorize]
public class SupportTicketsController : ControllerBase
{
    private readonly IProfileMenuService _profileMenu;

    public SupportTicketsController(IProfileMenuService profileMenu)
    {
        _profileMenu = profileMenu;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("my")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<SupportTicketDto>>), 200)]
    public async Task<IActionResult> MyTickets()
    {
        var data = await _profileMenu.GetSupportTicketsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<SupportTicketDto>>.Ok(data));
    }

    [HttpPost]
    [ProducesResponseType(typeof(ApiResponse<SupportTicketDto>), 200)]
    public async Task<IActionResult> Create([FromBody] CreateSupportTicketRequest request)
    {
        var data = await _profileMenu.CreateSupportTicketAsync(UserId, request);
        return Ok(ApiResponse<SupportTicketDto>.Ok(data, "Support ticket created."));
    }
}
