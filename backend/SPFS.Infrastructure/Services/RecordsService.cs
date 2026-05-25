using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Records;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class RecordsService : IRecordsService
{
    private readonly AppDbContext _db;

    public RecordsService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<IReadOnlyList<MedicalHistoryRecordDto>> GetMedicalHistoryAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);

        var rows = await _db.MedicalHistoryRecords
            .AsNoTracking()
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.VisitDate)
            .ThenByDescending(r => r.Id)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<MedicalHistoryRecordDto> GetMedicalHistoryByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var row = await _db.MedicalHistoryRecords
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.PatientId == patientId)
            ?? throw new NotFoundException($"Medical history record #{id} not found.");

        return Map(row);
    }

    public async Task<IReadOnlyList<LabResultDto>> GetLabResultsAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);

        var rows = await _db.LabResults
            .AsNoTracking()
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.TestDate)
            .ThenByDescending(r => r.Id)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<LabResultDto> GetLabResultByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var row = await _db.LabResults
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.PatientId == patientId)
            ?? throw new NotFoundException($"Lab result #{id} not found.");

        return Map(row);
    }

    public async Task<IReadOnlyList<MedicationRecordDto>> GetMedicationsAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var today = DateTime.UtcNow.Date;

        var rows = await _db.MedicationSchedules
            .AsNoTracking()
            .Include(m => m.Prescription).ThenInclude(p => p.Doctor).ThenInclude(d => d.User)
            .Where(m => m.Prescription.PatientId == patientId)
            .OrderByDescending(m => m.StartDate)
            .ThenByDescending(m => m.MedicationScheduleId)
            .ToListAsync();

        return rows.Select(m => MapMedication(m, today)).ToList();
    }

    public async Task<MedicationRecordDto> GetMedicationByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var today = DateTime.UtcNow.Date;

        var row = await _db.MedicationSchedules
            .AsNoTracking()
            .Include(m => m.Prescription).ThenInclude(p => p.Doctor).ThenInclude(d => d.User)
            .Where(m => m.MedicationScheduleId == id && m.Prescription.PatientId == patientId)
            .FirstOrDefaultAsync()
            ?? throw new NotFoundException($"Medication record #{id} not found.");

        return MapMedication(row, today);
    }

    public async Task<IReadOnlyList<AllergyRecordDto>> GetAllergiesAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);

        var rows = await _db.AllergyRecords
            .AsNoTracking()
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.RecordedAt)
            .ThenByDescending(r => r.Id)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<AllergyRecordDto> GetAllergyByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var row = await _db.AllergyRecords
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.PatientId == patientId)
            ?? throw new NotFoundException($"Allergy record #{id} not found.");

        return Map(row);
    }

    public async Task<IReadOnlyList<VitalSignRecordDto>> GetVitalSignsAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);

        var rows = await _db.VitalSignRecords
            .AsNoTracking()
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.RecordedAt)
            .ThenByDescending(r => r.Id)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<VitalSignRecordDto> GetVitalSignByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var row = await _db.VitalSignRecords
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.PatientId == patientId)
            ?? throw new NotFoundException($"Vital sign record #{id} not found.");

        return Map(row);
    }

    public async Task<IReadOnlyList<PatientDocumentDto>> GetDocumentsAsync(string patientUserId)
    {
        var patientId = await GetPatientIdAsync(patientUserId);

        var rows = await _db.PatientDocuments
            .AsNoTracking()
            .Where(r => r.PatientId == patientId)
            .OrderByDescending(r => r.UploadedAt)
            .ThenByDescending(r => r.Id)
            .ToListAsync();

        return rows.Select(Map).ToList();
    }

    public async Task<PatientDocumentDto> GetDocumentByIdAsync(string patientUserId, int id)
    {
        var patientId = await GetPatientIdAsync(patientUserId);
        var row = await _db.PatientDocuments
            .AsNoTracking()
            .FirstOrDefaultAsync(r => r.Id == id && r.PatientId == patientId)
            ?? throw new NotFoundException($"Patient document #{id} not found.");

        return Map(row);
    }

    public async Task<PatientDocumentDownloadDto> GetDocumentDownloadAsync(string patientUserId, int id)
    {
        var doc = await GetDocumentByIdAsync(patientUserId, id);

        if (string.IsNullOrWhiteSpace(doc.FileUrl))
            throw new NotFoundException($"Patient document #{id} does not have a downloadable file.");

        return new PatientDocumentDownloadDto
        {
            Id = doc.Id,
            FileName = doc.FileName,
            FileUrl = doc.FileUrl
        };
    }

    private async Task<int> GetPatientIdAsync(string patientUserId)
    {
        var patient = await _db.Patients
            .AsNoTracking()
            .Where(p => p.UserId == patientUserId)
            .Select(p => new { p.PatientId })
            .FirstOrDefaultAsync()
            ?? throw new ForbiddenException("Caller is not a registered patient.");

        return patient.PatientId;
    }

    private static MedicalHistoryRecordDto Map(MedicalHistoryRecord r) => new()
    {
        Id = r.Id,
        PatientId = r.PatientId,
        Title = r.Title,
        Description = r.Description,
        Diagnosis = r.Diagnosis,
        DoctorName = r.DoctorName,
        VisitDate = r.VisitDate,
        Notes = r.Notes,
        CreatedAt = r.CreatedAt,
        UpdatedAt = r.UpdatedAt
    };

    private static LabResultDto Map(LabResult r) => new()
    {
        Id = r.Id,
        PatientId = r.PatientId,
        TestName = r.TestName,
        ResultValue = r.ResultValue,
        Unit = r.Unit,
        ReferenceRange = r.ReferenceRange,
        Status = r.Status,
        LabName = r.LabName,
        TestDate = r.TestDate,
        Notes = r.Notes,
        AttachmentUrl = r.AttachmentUrl,
        CreatedAt = r.CreatedAt
    };

    private static MedicationRecordDto MapMedication(MedicationSchedule m, DateTime today) => new()
    {
        Id = m.MedicationScheduleId,
        PatientId = m.Prescription.PatientId,
        MedicineName = m.MedicineName,
        Dosage = m.DosageAmount,
        Frequency = m.TimesPerDay == 1 ? "Once daily" : $"{m.TimesPerDay} times daily",
        StartDate = m.StartDate,
        EndDate = m.EndDate,
        Instructions = string.IsNullOrWhiteSpace(m.Notes) ? m.Prescription.Notes : m.Notes,
        PrescribedBy = m.Prescription.Doctor.User.FullName,
        IsActive = m.StartDate.Date <= today && m.EndDate.Date >= today,
        CreatedAt = m.Prescription.IssuedAt
    };

    private static AllergyRecordDto Map(AllergyRecord r) => new()
    {
        Id = r.Id,
        PatientId = r.PatientId,
        Allergen = r.Allergen,
        Reaction = r.Reaction,
        Severity = r.Severity,
        Notes = r.Notes,
        RecordedAt = r.RecordedAt,
        CreatedAt = r.CreatedAt
    };

    private static VitalSignRecordDto Map(VitalSignRecord r) => new()
    {
        Id = r.Id,
        PatientId = r.PatientId,
        BloodPressureSystolic = r.BloodPressureSystolic,
        BloodPressureDiastolic = r.BloodPressureDiastolic,
        HeartRate = r.HeartRate,
        Temperature = r.Temperature,
        OxygenSaturation = r.OxygenSaturation,
        Weight = r.Weight,
        Height = r.Height,
        RecordedAt = r.RecordedAt,
        Notes = r.Notes,
        CreatedAt = r.CreatedAt
    };

    private static PatientDocumentDto Map(PatientDocument r) => new()
    {
        Id = r.Id,
        PatientId = r.PatientId,
        Title = r.Title,
        DocumentType = r.DocumentType,
        FileName = r.FileName,
        FileUrl = r.FileUrl,
        UploadedAt = r.UploadedAt,
        UploadedByUserId = r.UploadedByUserId,
        Notes = r.Notes
    };
}
