using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using SPFS.Application.Interfaces;
using SPFS.Application.Services;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Auth;
using SPFS.Infrastructure.BackgroundServices;
using SPFS.Infrastructure.Persistence;
using SPFS.Infrastructure.Services;
using SPFS.Infrastructure.Services.FollowUpModule;
using SPFS.Infrastructure.Services.MedicalChat;


namespace SPFS.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services, IConfiguration config)
    {
        // ───── EF Core ─────
        services.AddDbContext<AppDbContext>(opt =>
            opt.UseSqlServer(config.GetConnectionString("DefaultConnection")));

        // ───── Identity ─────
        services.AddIdentity<ApplicationUser, IdentityRole>(options =>
        {
            options.Password.RequireDigit = true;
            options.Password.RequireLowercase = true;
            options.Password.RequireUppercase = false;
            options.Password.RequireNonAlphanumeric = false;
            options.Password.RequiredLength = 6;
            options.User.RequireUniqueEmail = true;
        })
        .AddEntityFrameworkStores<AppDbContext>()
        .AddDefaultTokenProviders();

        // ───── JWT ─────
        var jwtSection = config.GetSection(JwtSettings.SectionName);
        services.Configure<JwtSettings>(jwtSection);
        var jwt = jwtSection.Get<JwtSettings>()
            ?? throw new InvalidOperationException("JwtSettings missing in configuration.");

        services.AddAuthentication(options =>
        {
            options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultScheme = JwtBearerDefaults.AuthenticationScheme;
        })
        .AddJwtBearer(options =>
        {
            options.RequireHttpsMetadata = false; // enable in prod
            options.SaveToken = true;
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuer = true,
                ValidateAudience = true,
                ValidateLifetime = true,
                ValidateIssuerSigningKey = true,
                ValidIssuer = jwt.Issuer,
                ValidAudience = jwt.Audience,
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Secret)),
                ClockSkew = TimeSpan.FromMinutes(1)
            };
            options.Events = new JwtBearerEvents
            {
                OnMessageReceived = context =>
                {
                    var accessToken = context.Request.Query["access_token"].ToString();
                    var path = context.HttpContext.Request.Path;
                    if (!string.IsNullOrEmpty(accessToken)
                        && path.StartsWithSegments("/hubs/emergencies"))
                    {
                        context.Token = accessToken;
                    }

                    return Task.CompletedTask;
                }
            };
        });

        services.AddAuthorization();
        services.Configure<ChatbotOptions>(config.GetSection(ChatbotOptions.SectionName));

        // ───── Auth services ─────
        services.AddScoped<IJwtService, JwtService>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IAdminService, AdminService>();

        // ───── Doctor module services ─────
        services.AddSingleton<IMedicationScheduleExpander, MedicationScheduleExpander>();
        services.AddScoped<INotificationSender, NotificationSender>();
        services.AddScoped<IInAppNotificationService, InAppNotificationService>();
        services.AddScoped<IDoctorService, DoctorService>();
        services.AddScoped<IDoctorDirectoryService, DoctorDirectoryService>();
        services.AddScoped<IAppointmentService, AppointmentService>();
        services.AddScoped<IPrescriptionService, PrescriptionService>();
        services.AddScoped<IPatientFollowUpService, PatientFollowUpService>();
        services.AddScoped<IPatientService, PatientService>();
        services.AddScoped<IRecordsService, RecordsService>();
        services.AddScoped<IProfileMenuService, ProfileMenuService>();
        services.AddScoped<IFamilyService, FamilyService>();
        services.AddScoped<IFollowUpScheduler, FollowUpScheduler>();
        services.AddScoped<IEmergencyService, EmergencyService>();
        services.AddScoped<IMedicineService, MedicineService>();
        services.AddScoped<IPharmacyOrderService, PharmacyOrderService>();
        services.AddScoped<IMedicalEncyclopediaService, MedicalEncyclopediaService>();
        services.AddScoped<IBloodBankService, BloodBankService>();
        services.AddScoped<ICriticalCareService, CriticalCareService>();
        services.AddScoped<IMedicalChatbotService, MedicalChatbotService>();
        services.AddHttpClient<IChatbotAiProvider, ClaudeChatbotAiProvider>();

        // ───── Post-Discharge Follow-up module ─────
        services.AddScoped<IRiskScoringService, RiskScoringService>();
        services.AddScoped<IRiskAlertService, RiskAlertService>();
        services.AddScoped<IFollowUpPlanService, FollowUpPlanService>();
        services.AddScoped<IMedicationLogService, MedicationLogService>();
        services.AddScoped<IPatientQrService, PatientQrService>();
        services.AddScoped<IScheduleSyncService, ScheduleSyncService>();

        // ───── Background workers ─────
        services.AddHostedService<MedicationReminderWorker>();
        services.AddHostedService<FollowUpWorker>();
        services.AddHostedService<PatientFollowUpWorker>();
        services.AddHostedService<MissedMedicationWorker>();

        return services;
    }
}
