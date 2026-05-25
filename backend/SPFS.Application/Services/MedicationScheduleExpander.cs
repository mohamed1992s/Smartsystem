using SPFS.Application.Interfaces;

namespace SPFS.Application.Services;

/// <summary>
/// Default implementation: divides a 24h day into <c>TimesPerDay</c> equal slots,
/// anchoring on 08:00 local-equivalent UTC for the first dose. The output is
/// always in UTC and ordered ascending.
/// </summary>
public class MedicationScheduleExpander : IMedicationScheduleExpander
{
    /// <summary>Hour of the day (UTC) at which the first daily dose is anchored.</summary>
    private const int FirstDoseHourUtc = 8;

    public IReadOnlyList<DateTime> Expand(int timesPerDay, DateTime startDate, DateTime endDate)
    {
        if (timesPerDay <= 0) throw new ArgumentOutOfRangeException(nameof(timesPerDay));
        if (endDate.Date < startDate.Date) throw new ArgumentException("EndDate must be >= StartDate.");

        var stepHours = 24.0 / timesPerDay;
        var doses = new List<DateTime>();

        for (var day = startDate.Date; day <= endDate.Date; day = day.AddDays(1))
        {
            var anchor = DateTime.SpecifyKind(day.AddHours(FirstDoseHourUtc), DateTimeKind.Utc);
            for (var i = 0; i < timesPerDay; i++)
            {
                doses.Add(anchor.AddHours(stepHours * i));
            }
        }

        return doses;
    }
}
