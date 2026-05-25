using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SPFS.Application.DTOs.Records;
using SPFS.Application.Interfaces;
using SPFS.Domain.Common;
using SPFS.Domain.Enums;

namespace SPFS.API.Controllers;

[ApiController]
[Route("api/records")]
[Authorize(Roles = RoleNames.Patient)]
public class RecordsController : ControllerBase
{
    private readonly IRecordsService _records;

    public RecordsController(IRecordsService records)
    {
        _records = records;
    }

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet("medical-history")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicalHistoryRecordDto>>), 200)]
    public async Task<IActionResult> MedicalHistory()
    {
        var data = await _records.GetMedicalHistoryAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<MedicalHistoryRecordDto>>.Ok(data));
    }

    [HttpGet("medical-history/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<MedicalHistoryRecordDto>), 200)]
    public async Task<IActionResult> MedicalHistoryById(int id)
    {
        var data = await _records.GetMedicalHistoryByIdAsync(UserId, id);
        return Ok(ApiResponse<MedicalHistoryRecordDto>.Ok(data));
    }

    [HttpGet("lab-results")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<LabResultDto>>), 200)]
    public async Task<IActionResult> LabResults()
    {
        var data = await _records.GetLabResultsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<LabResultDto>>.Ok(data));
    }

    [HttpGet("lab-results/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<LabResultDto>), 200)]
    public async Task<IActionResult> LabResultById(int id)
    {
        var data = await _records.GetLabResultByIdAsync(UserId, id);
        return Ok(ApiResponse<LabResultDto>.Ok(data));
    }

    [HttpGet("medications")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<MedicationRecordDto>>), 200)]
    public async Task<IActionResult> Medications()
    {
        var data = await _records.GetMedicationsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<MedicationRecordDto>>.Ok(data));
    }

    [HttpGet("medications/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<MedicationRecordDto>), 200)]
    public async Task<IActionResult> MedicationById(int id)
    {
        var data = await _records.GetMedicationByIdAsync(UserId, id);
        return Ok(ApiResponse<MedicationRecordDto>.Ok(data));
    }

    [HttpGet("allergies")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<AllergyRecordDto>>), 200)]
    public async Task<IActionResult> Allergies()
    {
        var data = await _records.GetAllergiesAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<AllergyRecordDto>>.Ok(data));
    }

    [HttpGet("allergies/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<AllergyRecordDto>), 200)]
    public async Task<IActionResult> AllergyById(int id)
    {
        var data = await _records.GetAllergyByIdAsync(UserId, id);
        return Ok(ApiResponse<AllergyRecordDto>.Ok(data));
    }

    [HttpGet("vital-signs")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<VitalSignRecordDto>>), 200)]
    public async Task<IActionResult> VitalSigns()
    {
        var data = await _records.GetVitalSignsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<VitalSignRecordDto>>.Ok(data));
    }

    [HttpGet("vital-signs/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<VitalSignRecordDto>), 200)]
    public async Task<IActionResult> VitalSignById(int id)
    {
        var data = await _records.GetVitalSignByIdAsync(UserId, id);
        return Ok(ApiResponse<VitalSignRecordDto>.Ok(data));
    }

    [HttpGet("documents")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<PatientDocumentDto>>), 200)]
    public async Task<IActionResult> Documents()
    {
        var data = await _records.GetDocumentsAsync(UserId);
        return Ok(ApiResponse<IReadOnlyList<PatientDocumentDto>>.Ok(data));
    }

    [HttpGet("documents/{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<PatientDocumentDto>), 200)]
    public async Task<IActionResult> DocumentById(int id)
    {
        var data = await _records.GetDocumentByIdAsync(UserId, id);
        return Ok(ApiResponse<PatientDocumentDto>.Ok(data));
    }

    [HttpGet("documents/{id:int}/download")]
    [ProducesResponseType(typeof(ApiResponse<PatientDocumentDownloadDto>), 200)]
    public async Task<IActionResult> DownloadDocument(int id)
    {
        var data = await _records.GetDocumentDownloadAsync(UserId, id);
        return Ok(ApiResponse<PatientDocumentDownloadDto>.Ok(data));
    }
}
