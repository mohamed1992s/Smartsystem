using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi.Models;
using SPFS.API.Hubs;
using SPFS.API.Middleware;
using SPFS.Infrastructure;
using SPFS.Infrastructure.Persistence;

var builder = WebApplication.CreateBuilder(args);

// ───── MVC + Validation ─────
builder.Services
    .AddControllers()
    .AddJsonOptions(o =>
    {
        o.JsonSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.CamelCase;
        o.JsonSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter());
    });

builder.Services.AddSignalR()
    .AddJsonProtocol(o =>
    {
        o.PayloadSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.CamelCase;
        o.PayloadSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter());
    });

builder.Services.AddDbContext<AppDbContext>(options =>
options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddEndpointsApiExplorer();

// ───── Swagger with JWT support ─────
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Smart Patient Follow-up System API",
        Version = "v1",
        Description = "Backend API for the SPFS post-discharge monitoring platform."
    });

    var scheme = new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Description = "Enter: Bearer {your JWT}",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.ApiKey,
        Scheme = "Bearer",
        Reference = new OpenApiReference
        {
            Type = ReferenceType.SecurityScheme,
            Id = "Bearer"
        }
    };
    c.AddSecurityDefinition("Bearer", scheme);
    c.AddSecurityRequirement(new OpenApiSecurityRequirement { { scheme, Array.Empty<string>() } });
});

// ───── CORS (Flutter app) ─────
const string FlutterCors = "FlutterCors";
builder.Services.AddCors(options =>
{
    options.AddPolicy(FlutterCors, policy =>
    {
        var origins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>()
                      ?? Array.Empty<string>();
        if (origins.Length == 0)
        {
            policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
        }
        else
        {
            policy.WithOrigins(origins).AllowAnyHeader().AllowAnyMethod();
        }
    });
});

// ───── Application infrastructure (EF, Identity, JWT, Services) ─────
builder.Services.AddInfrastructure(builder.Configuration);

var app = builder.Build();

// ───── Apply migrations + seed default admin ─────
await DbSeeder.SeedAsync(app.Services, app.Environment.IsDevelopment());

// ───── Pipeline ─────
app.UseMiddleware<ExceptionMiddleware>();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseCors(FlutterCors);

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapHub<EmergencyHub>("/hubs/emergencies");

app.Run();
