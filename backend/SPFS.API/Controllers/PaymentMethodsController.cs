using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Profile;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/payment-methods")]
[Authorize]
public class PaymentMethodsController : ControllerBase
{
    private readonly IProfileMenuService _profileMenu;

    public PaymentMethodsController(IProfileMenuService profileMenu)
    {
        _profileMenu = profileMenu;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PaymentMethodDto>>), 200)]
    public async Task<IActionResult> List()
    {
        var data = await _profileMenu.GetPaymentMethodsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<PaymentMethodDto>>.Ok(data));
    }

    [HttpPost]
    [ProducesResponseType(typeof(ApiResponse<PaymentMethodDto>), 200)]
    public async Task<IActionResult> Create([FromBody] CreatePaymentMethodRequest request)
    {
        var data = await _profileMenu.AddPaymentMethodAsync(UserId, request);
        return Ok(ApiResponse<PaymentMethodDto>.Ok(data, "Payment method added."));
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> Delete(int id)
    {
        await _profileMenu.DeletePaymentMethodAsync(UserId, id);
        return Ok(ApiResponse<object>.Ok(new { }, "Payment method deleted."));
    }

    [HttpPatch("{id:int}/set-default")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> SetDefault(int id)
    {
        await _profileMenu.SetDefaultPaymentMethodAsync(UserId, id);
        return Ok(ApiResponse<object>.Ok(new { }, "Default payment method updated."));
    }
}
