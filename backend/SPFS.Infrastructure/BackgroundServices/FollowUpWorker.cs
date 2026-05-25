using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using SPFS.Application.Interfaces;

namespace SPFS.Infrastructure.BackgroundServices;

/// <summary>
/// Wakes up every few minutes and asks the <see cref="IFollowUpScheduler"/>
/// to push "How are you feeling today?" messages to every patient whose
/// next follow-up time has elapsed (cadence = 7d / 3d / 1d).
/// </summary>
public class FollowUpWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<FollowUpWorker> _log;

    private static readonly TimeSpan TickInterval = TimeSpan.FromMinutes(5);

    public FollowUpWorker(IServiceScopeFactory scopes, ILogger<FollowUpWorker> log)
    {
        _scopes = scopes;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _log.LogInformation("FollowUpWorker started.");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = _scopes.CreateScope();
                var scheduler = scope.ServiceProvider.GetRequiredService<IFollowUpScheduler>();
                await scheduler.ProcessDueFollowUpsAsync(stoppingToken);
            }
            catch (Exception ex)
            {
                _log.LogError(ex, "FollowUpWorker tick failed.");
            }

            try { await Task.Delay(TickInterval, stoppingToken); }
            catch (TaskCanceledException) { /* shutting down */ }
        }
    }
}
