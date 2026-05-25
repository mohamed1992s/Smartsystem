using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using SPFS.Application.Interfaces;

namespace SPFS.Infrastructure.BackgroundServices;

/// <summary>
/// Sweeps medication doses that are still <c>Pending</c> 1 hour after
/// their scheduled time and marks them as <c>Missed</c>. Then evaluates
/// the per-patient daily count and raises a Moderate alert when 2+ doses
/// have been missed in the same day.
/// </summary>
public class MissedMedicationWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<MissedMedicationWorker> _log;
    private static readonly TimeSpan TickInterval = TimeSpan.FromMinutes(5);

    public MissedMedicationWorker(IServiceScopeFactory scopes, ILogger<MissedMedicationWorker> log)
    {
        _scopes = scopes;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _log.LogInformation("MissedMedicationWorker started.");
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = _scopes.CreateScope();
                var svc = scope.ServiceProvider.GetRequiredService<IMedicationLogService>();
                await svc.ProcessMissedDosesAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _log.LogError(ex, "MissedMedicationWorker tick failed.");
            }

            try { await Task.Delay(TickInterval, stoppingToken); }
            catch (TaskCanceledException) { /* shutting down */ }
        }
    }
}
