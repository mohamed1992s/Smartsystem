using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

/// <summary>
/// EF Core configuration for the new "Post-Discharge Follow-up" module
/// entities. Kept in a separate file so we don't touch the existing
/// <see cref="AppDbContext.OnModelCreating"/> in a risky way; it is
/// invoked from <c>AppDbContextExtensions.ConfigureFollowUpModule</c>.
///
/// CASCADE policy (Step-1 multi-path analysis):
///  • All Patient → child FKs use <see cref="DeleteBehavior.Restrict"/>
///    because Patient is the data root and cascading would create the
///    classic "multiple cascade paths" error in SQL Server.
///  • Doctor → child FKs (FollowUpPlan, RiskAlert) use Restrict for the
///    same reason as in the existing context (a doctor cannot wipe
///    historical clinical data).
///  • Owned aggregates use Cascade ONLY on the single owning path:
///       FollowUpPlan → FollowUpQuestion           (Cascade)
///       FollowUpResponse → FollowUpAnswer         (Cascade)
///    The secondary FK (FollowUpQuestion ← FollowUpAnswer) uses
///    <see cref="DeleteBehavior.Restrict"/> so deleting a question that
///    has historical answers fails loudly rather than silently dropping
///    audit data.
///  • RiskAlert → FollowUpResponse (FollowUpResponseId) uses SetNull so
///    the alert survives if the response gets purged.
///  • PatientQrCode → Patient uses Restrict (Patient is the data root).
///  • MedicationLog → (Patient, MedicationSchedule, MedicationDose) all
///    use Restrict — every dose/schedule/patient is reachable from
///    Prescription which already has its own cascade tree, so adding
///    cascading here would be a second path.
/// </summary>
public static class FollowUpModuleModelConfig
{
    public static void ConfigureFollowUpModule(this ModelBuilder b)
    {
        // ─────────── FollowUpPlan ───────────
        b.Entity<FollowUpPlan>(e =>
        {
            e.ToTable(DatabaseTableNames.FollowUpPlans);
            e.HasKey(x => x.FollowUpPlanId);
            e.Property(x => x.RiskLevel).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.Notes).HasMaxLength(2000);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.Status });
            e.HasIndex(x => new { x.Status, x.NextPromptAt });
        });

        // ─────────── FollowUpQuestion (owned by FollowUpPlan) ───────────
        b.Entity<FollowUpQuestion>(e =>
        {
            e.ToTable(DatabaseTableNames.FollowUpQuestions);
            e.HasKey(x => x.FollowUpQuestionId);
            e.Property(x => x.Code).IsRequired().HasMaxLength(64);
            e.Property(x => x.Text).IsRequired().HasMaxLength(500);

            e.HasOne(x => x.FollowUpPlan)
                .WithMany(p => p.Questions)
                .HasForeignKey(x => x.FollowUpPlanId)
                .OnDelete(DeleteBehavior.Cascade); // single owning path
        });

        // ─────────── FollowUpResponse ───────────
        b.Entity<FollowUpResponse>(e =>
        {
            e.ToTable(DatabaseTableNames.FollowUpResponses);
            e.HasKey(x => x.FollowUpResponseId);
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.RiskLevel).HasConversion<int>();
            e.Property(x => x.Comment).HasMaxLength(2000);

            e.HasOne(x => x.FollowUpPlan)
                .WithMany(p => p.Responses)
                .HasForeignKey(x => x.FollowUpPlanId)
                .OnDelete(DeleteBehavior.Restrict); // plan deletion shouldn't wipe audit

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.CreatedAt });
        });

        // ─────────── FollowUpAnswer (owned by FollowUpResponse) ───────────
        b.Entity<FollowUpAnswer>(e =>
        {
            e.ToTable(DatabaseTableNames.FollowUpAnswers);
            e.HasKey(x => x.FollowUpAnswerId);
            e.Property(x => x.QuestionCode).IsRequired().HasMaxLength(64);
            e.Property(x => x.Answer).HasConversion<int>();

            e.HasOne(x => x.FollowUpResponse)
                .WithMany(r => r.Answers)
                .HasForeignKey(x => x.FollowUpResponseId)
                .OnDelete(DeleteBehavior.Cascade); // single owning path

            e.HasOne(x => x.FollowUpQuestion)
                .WithMany()
                .HasForeignKey(x => x.FollowUpQuestionId)
                .OnDelete(DeleteBehavior.Restrict); // protect history
        });

        // ─────────── RiskAlert ───────────
        b.Entity<RiskAlert>(e =>
        {
            e.ToTable(DatabaseTableNames.RiskAlerts);
            e.HasKey(x => x.RiskAlertId);
            e.Property(x => x.Type).HasConversion<int>();
            e.Property(x => x.Severity).HasConversion<int>();
            e.Property(x => x.RiskLevel).HasConversion<int>();
            e.Property(x => x.Message).IsRequired().HasMaxLength(1000);
            e.Property(x => x.ResolutionNotes).HasMaxLength(2000);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            // Optional FK; keep alert if response is purged.
            e.HasOne<FollowUpResponse>()
                .WithMany()
                .HasForeignKey(x => x.FollowUpResponseId)
                .OnDelete(DeleteBehavior.SetNull);

            e.HasIndex(x => new { x.PatientId, x.Resolved, x.RaisedAt });
            e.HasIndex(x => new { x.DoctorId, x.Resolved, x.RaisedAt });
        });

        // ─────────── MedicationLog ───────────
        b.Entity<MedicationLog>(e =>
        {
            e.ToTable(DatabaseTableNames.MedicationLogs);
            e.HasKey(x => x.MedicationLogId);
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.Notes).HasMaxLength(1000);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.MedicationSchedule)
                .WithMany()
                .HasForeignKey(x => x.MedicationScheduleId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.MedicationDose)
                .WithMany()
                .HasForeignKey(x => x.MedicationDoseId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.Status });
            e.HasIndex(x => x.MedicationDoseId).IsUnique();
        });

        // ─────────── PatientQrCode ───────────
        b.Entity<PatientQrCode>(e =>
        {
            e.ToTable(DatabaseTableNames.PatientQrCodes);
            e.HasKey(x => x.PatientQrCodeId);
            e.Property(x => x.TokenHash).IsRequired().HasMaxLength(128);
            e.Property(x => x.Nonce).IsRequired().HasMaxLength(64);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.Revoked, x.CreatedAt });
        });
    }
}
