namespace SPFS.Domain.Enums;

public enum LabResultStatus
{
    Normal = 1,
    High = 2,
    Low = 3,
    Critical = 4,
    Pending = 5
}

public enum AllergySeverity
{
    Mild = 1,
    Moderate = 2,
    Severe = 3
}

public enum PatientDocumentType
{
    Report = 1,
    Prescription = 2,
    LabResult = 3,
    Scan = 4,
    Other = 5
}
