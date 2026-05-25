using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using SPFS.Application.Interfaces;

namespace SPFS.Infrastructure.BackgroundServices;

/// <summary>
/// Drives the new <see cref="IFollowUpPlanService"/> cadence engine.
/// Runs every 60s and emits "How are you feeling?" prompts for active
/// follow-up plans whose <c>NextPromptAt</c> is due. Independent of the
/// legacy <c>FollowUpWorker</c> which only handles the simple
/// <c>Patient.NextFollowUpAt</c> path.
/// </summary>
public class PatientFollowUpWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<PatientFollowUpWorker> _log;
    private static readonly TimeSpan TickInterval = TimeSpan.FromMinutes(1);

    public PatientFollowUpWorker(IServiceScopeFactory scopes, ILogger<PatientFollowUpWorker> log)
    {
        _scopes = scopes;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _log.LogInformation("PatientFollowUpWorker started.");
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = _scopes.CreateScope();
                var svc = scope.ServiceProvider.GetRequiredService<IFollowUpPlanService>();
                await svc.ProcessDuePromptsAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _log.LogError(ex, "PatientFollowUpWorker tick failed.");
            }

            try { await Task.Delay(TickInterval, stoppingToken); }
            catch (TaskCanceledException) { /* shutting down */ }
        }
    }
}
