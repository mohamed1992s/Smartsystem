using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.MedicalChat;
using SPFS.Application.Interfaces;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/medical-chat")]
[Authorize(Roles = RoleNames.Patient)]
public class MedicalChatController : ControllerBase
{
    private readonly IMedicalChatbotService _chatbot;
    private readonly IWebHostEnvironment _env;

    public MedicalChatController(
        IMedicalChatbotService chatbot,
        IWebHostEnvironment env)
    {
        _chatbot = chatbot;
        _env = env;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpPost("sessions")]
    [ProducesResponseType(typeof(object), 200)]
    public async Task<IActionResult> CreateSession(
        [FromBody] CreateMedicalChatSessionRequest request,
        CancellationToken ct)
    {
        var sessionId = await _chatbot.CreateSessionAsync(UserId, request, ct);
        return Ok(new { sessionId });
    }

    [HttpGet("sessions")]
    [ProducesResponseType(typeof(object), 200)]
    public async Task<IActionResult> GetSessions(CancellationToken ct)
    {
        var sessions = await _chatbot.GetSessionsAsync(UserId, ct);
        return Ok(new { sessions });
    }

    [HttpGet("sessions/{sessionId:int}")]
    [ProducesResponseType(typeof(object), 200)]
    public async Task<IActionResult> GetSession(int sessionId, CancellationToken ct)
    {
        var details = await _chatbot.GetSessionAsync(UserId, sessionId, ct);
        return Ok(new
        {
            session = details.Session,
            messages = details.Messages
        });
    }

    [HttpPost("sessions/{sessionId:int}/messages")]
    [ProducesResponseType(typeof(MedicalChatResponseDto), 200)]
    public async Task<IActionResult> SendMessage(
        int sessionId,
        [FromBody] SendMedicalChatMessageRequest request,
        CancellationToken ct)
    {
        var response = await _chatbot.SendMessageAsync(UserId, sessionId, request, ct);
        return Ok(response);
    }

    [HttpGet("debug/config")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(MedicalChatDebugConfigDto), 200)]
    public IActionResult DebugConfig()
    {
        if (!_env.IsDevelopment())
        {
            return NotFound();
        }

        var config = _chatbot.GetDebugConfig();
        config.Environment = _env.EnvironmentName;
        return Ok(config);
    }

    [HttpGet("debug/routes")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(object), 200)]
    public IActionResult DebugRoutes()
    {
        if (!_env.IsDevelopment())
        {
            return NotFound();
        }

        return Ok(new
        {
            environment = _env.EnvironmentName,
            routes = new[]
            {
                "GET /api/medical-chat/sessions",
                "POST /api/medical-chat/sessions",
                "GET /api/medical-chat/sessions/{sessionId}",
                "POST /api/medical-chat/sessions/{sessionId}/messages",
                "GET /api/medical-chat/debug/config",
                "GET /api/medical-chat/debug/routes",
                "POST /api/medical-chat/debug/test"
            }
        });
    }

    [HttpPost("debug/test")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(MedicalChatDebugTestResponseDto), 200)]
    public async Task<IActionResult> DebugTest(
        [FromBody] MedicalChatDebugTestRequest request,
        CancellationToken ct)
    {
        if (!_env.IsDevelopment())
        {
            return NotFound();
        }

        var response = await _chatbot.DebugAnalyzeAsync(request.Message, ct);
        return Ok(response);
    }
}
