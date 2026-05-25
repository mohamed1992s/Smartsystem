using SPFS.Domain.Enums;

namespace SPFS.Domain.Entities;

public class FollowUpRecord
{
    public int RecordId { get; set; }

    public int PatientId { get; set; }
    public Patient Patient { get; set; } = null!;

    public int DoctorId { get; set; }
    public Doctor Doctor { get; set; } = null!;

    public DateTime Date { get; set; }
    public string Notes { get; set; } = string.Empty;
    public FollowUpStatus Status { get; set; }

    /// <summary>
    /// When true, family members linked to this patient may read this record.
    /// </summary>
    public bool IsVisibleToFamily { get; set; }
}
