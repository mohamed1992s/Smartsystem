namespace SPFS.Application.Interfaces;

/// <summary>
/// Pure domain helper that turns "TimesPerDay × [StartDate, EndDate]"
/// into a structured list of UTC dose times. Lives in Application so it
/// can be unit-tested without EF.
/// </summary>
public interface IMedicationScheduleExpander
{
    IReadOnlyList<DateTime> Expand(int timesPerDay, DateTime startDate, DateTime endDate);
}
