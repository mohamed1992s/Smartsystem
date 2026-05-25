using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.BloodBank;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/blood-bank")]
[Authorize]
public class BloodBankController : ControllerBase
{
    private const string PatientDoctorAdminRoles =
        RoleNames.Patient + "," + RoleNames.Doctor + "," + RoleNames.ServiceManagement;

    private readonly IBloodBankService _bloodBank;

    public BloodBankController(IBloodBankService bloodBank)
    {
        _bloodBank = bloodBank;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;
    private bool IsAdmin => User.IsInRole(RoleNames.ServiceManagement);
    private bool IsDoctor => User.IsInRole(RoleNames.Doctor);
    private bool IsPatient => User.IsInRole(RoleNames.Patient);

    [HttpGet("inventory")]
    [Authorize(Roles = PatientDoctorAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<BloodInventoryDto>>), 200)]
    public async Task<IActionResult> GetInventory(CancellationToken ct)
    {
        var data = await _bloodBank.GetInventoryAsync(ct);
        return Ok(ApiResponse<IReadOnlyList<BloodInventoryDto>>.Ok(data));
    }

    [HttpGet("inventory/{bloodType}")]
    [Authorize(Roles = PatientDoctorAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<BloodInventoryDto>), 200)]
    public async Task<IActionResult> GetInventoryByType(string bloodType, CancellationToken ct)
    {
        var data = await _bloodBank.GetInventoryByTypeAsync(bloodType, ct);
        return Ok(ApiResponse<BloodInventoryDto>.Ok(data));
    }

    [HttpGet("inventory/low-stock")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<BloodInventoryDto>>), 200)]
    public async Task<IActionResult> GetLowStock(CancellationToken ct)
    {
        var data = await _bloodBank.GetLowStockAsync(ct);
        return Ok(ApiResponse<IReadOnlyList<BloodInventoryDto>>.Ok(data));
    }

    [HttpPatch("inventory/adjust")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<BloodInventoryDto>), 200)]
    public async Task<IActionResult> AdjustInventory(
        [FromBody] AdjustBloodInventoryRequest request,
        CancellationToken ct)
    {
        var data = await _bloodBank.AdjustInventoryAsync(request, UserId, ct);
        return Ok(ApiResponse<BloodInventoryDto>.Ok(data, "Blood inventory adjusted."));
    }

    [HttpGet("donations")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<BloodDonationDto>>), 200)]
    public async Task<IActionResult> GetDonations(CancellationToken ct)
    {
        var data = await _bloodBank.GetDonationsAsync(ct);
        return Ok(ApiResponse<IReadOnlyList<BloodDonationDto>>.Ok(data));
    }

    [HttpPost("donations")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<BloodDonationDto>), 200)]
    public async Task<IActionResult> CreateDonation(
        [FromBody] CreateBloodDonationRequest request,
        CancellationToken ct)
    {
        var data = await _bloodBank.CreateDonationAsync(request, UserId, ct);
        return Ok(ApiResponse<BloodDonationDto>.Ok(data, "Blood donation added."));
    }

    [HttpGet("donations/{id:int}")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<BloodDonationDto>), 200)]
    public async Task<IActionResult> GetDonation(int id, CancellationToken ct)
    {
        var data = await _bloodBank.GetDonationAsync(id, ct);
        return Ok(ApiResponse<BloodDonationDto>.Ok(data));
    }

    [HttpPost("requests")]
    [Authorize(Roles = PatientDoctorAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<BloodRequestDto>), 200)]
    public async Task<IActionResult> CreateRequest(
        [FromBody] CreateBloodRequestRequest request,
        CancellationToken ct)
    {
        var data = await _bloodBank.CreateRequestAsync(
            request,
            UserId,
            IsAdmin,
            IsDoctor,
            IsPatient,
            ct);

        return Ok(ApiResponse<BloodRequestDto>.Ok(data, "Blood request submitted."));
    }

    [HttpGet("requests/my")]
    [Authorize(Roles = RoleNames.Patient + "," + RoleNames.Doctor)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<BloodRequestDto>>), 200)]
    public async Task<IActionResult> GetMyRequests(CancellationToken ct)
    {
        var data = await _bloodBank.GetMyRequestsAsync(UserId, IsDoctor, IsPatient, ct);
        return Ok(ApiResponse<IReadOnlyList<BloodRequestDto>>.Ok(data));
    }

    [HttpGet("requests")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<BloodRequestDto>>), 200)]
    public async Task<IActionResult> GetRequests(CancellationToken ct)
    {
        var data = await _bloodBank.GetAllRequestsAsync(ct);
        return Ok(ApiResponse<IReadOnlyList<BloodRequestDto>>.Ok(data));
    }

    [HttpGet("requests/{id:int}")]
    [Authorize(Roles = PatientDoctorAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<BloodRequestDto>), 200)]
    public async Task<IActionResult> GetRequest(int id, CancellationToken ct)
    {
        var data = await _bloodBank.GetRequestAsync(id, UserId, IsAdmin, IsDoctor, IsPatient, ct);
        return Ok(ApiResponse<BloodRequestDto>.Ok(data));
    }

    [HttpPatch("requests/{id:int}/status")]
    [Authorize(Roles = RoleNames.ServiceManagement)]
    [ProducesResponseType(typeof(ApiResponse<BloodRequestDto>), 200)]
    public async Task<IActionResult> UpdateRequestStatus(
        int id,
        [FromBody] UpdateBloodRequestStatusRequest request,
        CancellationToken ct)
    {
        var data = await _bloodBank.UpdateRequestStatusAsync(id, request, UserId, ct);
        return Ok(ApiResponse<BloodRequestDto>.Ok(data, "Blood request status updated."));
    }

    [HttpPatch("requests/{id:int}/cancel")]
    [Authorize(Roles = PatientDoctorAdminRoles)]
    [ProducesResponseType(typeof(ApiResponse<BloodRequestDto>), 200)]
    public async Task<IActionResult> CancelRequest(int id, CancellationToken ct)
    {
        var data = await _bloodBank.CancelRequestAsync(id, UserId, IsAdmin, IsDoctor, IsPatient, ct);
        return Ok(ApiResponse<BloodRequestDto>.Ok(data, "Blood request cancelled."));
    }
}
