using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

/// <summary>
/// Application DbContext for the Smart Patient Follow-Up System.
///
/// Delete-behavior policy (Step-1 cascade-path analysis):
///
///   • Patient is the data ROOT. Children of Patient (Appointment, Prescription,
///     PatientResponse, EmergencyAlert, FollowUpRecord, SymptomReport,
///     MedicationDose, FamilyMember) all point at PatientId. SQL Server
///     forbids more than one cascade path into the same child, AND the
///     classic Identity-User → Patient → child cascade also creates
///     "multiple cascade paths" (User cascades to Patient, then Patient
///     cascades to PatientResponse, but User → Notification → PatientResponse
///     is a second path). Therefore every Patient → child FK is
///     <see cref="DeleteBehavior.Restrict"/> — deleting a patient must be
///     an explicit, supervised admin operation in healthcare.
///
///   • Identity link tables (Doctor/Patient/FamilyMember → ApplicationUser)
///     and (Notification → ApplicationUser) use <see cref="DeleteBehavior.Restrict"/>
///     to remove the User → Patient → child cascade chain that triggers
///     SQL Server error 1785.
///
///   • Doctor → child (Appointment, Prescription, FollowUpRecord) is
///     <see cref="DeleteBehavior.Restrict"/> so a doctor account cannot
///     wipe historical clinical data.
///
///   • Owned aggregates use <see cref="DeleteBehavior.Cascade"/> only on
///     the SINGLE path they own:
///        Prescription → MedicationSchedule → MedicationDose
///     (no other parent reaches MedicationDose with a cascade).
///
///   • PatientResponse → Notification (FollowUpNotificationId) is
///     <see cref="DeleteBehavior.SetNull"/> so responses survive when a
///     follow-up notification is purged.
/// </summary>
public class AppDbContext : IdentityDbContext<ApplicationUser>
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<Doctor> Doctors => Set<Doctor>();
    public DbSet<Patient> Patients => Set<Patient>();
    public DbSet<FamilyMember> FamilyMembers => Set<FamilyMember>();
    public DbSet<FollowUpRecord> FollowUpRecords => Set<FollowUpRecord>();
    public DbSet<SymptomReport> SymptomReports => Set<SymptomReport>();
    public DbSet<MedicalChatSession> MedicalChatSessions => Set<MedicalChatSession>();
    public DbSet<MedicalChatMessage> MedicalChatMessages => Set<MedicalChatMessage>();
    public DbSet<Message> Messages => Set<Message>();

    // Doctor module
    public DbSet<Appointment> Appointments => Set<Appointment>();
    public DbSet<Prescription> Prescriptions => Set<Prescription>();
    public DbSet<MedicationSchedule> MedicationSchedules => Set<MedicationSchedule>();
    public DbSet<MedicationDose> MedicationDoses => Set<MedicationDose>();
    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<PaymentMethod> PaymentMethods => Set<PaymentMethod>();
    public DbSet<SupportTicket> SupportTickets => Set<SupportTicket>();
    public DbSet<PatientResponse> PatientResponses => Set<PatientResponse>();
    public DbSet<EmergencyAlert> EmergencyAlerts => Set<EmergencyAlert>();
    public DbSet<Emergency> Emergencies => Set<Emergency>();
    public DbSet<EmergencyLog> EmergencyLogs => Set<EmergencyLog>();
    public DbSet<MedicalHistoryRecord> MedicalHistoryRecords => Set<MedicalHistoryRecord>();
    public DbSet<LabResult> LabResults => Set<LabResult>();
    public DbSet<AllergyRecord> AllergyRecords => Set<AllergyRecord>();
    public DbSet<VitalSignRecord> VitalSignRecords => Set<VitalSignRecord>();
    public DbSet<PatientDocument> PatientDocuments => Set<PatientDocument>();
    public DbSet<MedicalArticleCategory> MedicalArticleCategories => Set<MedicalArticleCategory>();
    public DbSet<MedicalArticle> MedicalArticles => Set<MedicalArticle>();
    public DbSet<BloodInventory> BloodInventories => Set<BloodInventory>();
    public DbSet<BloodDonation> BloodDonations => Set<BloodDonation>();
    public DbSet<BloodRequest> BloodRequests => Set<BloodRequest>();
    public DbSet<BloodInventoryLog> BloodInventoryLogs => Set<BloodInventoryLog>();
    public DbSet<IcuRoom> IcuRooms => Set<IcuRoom>();
    public DbSet<IcuBooking> IcuBookings => Set<IcuBooking>();
    public DbSet<NeonatalIncubator> NeonatalIncubators => Set<NeonatalIncubator>();
    public DbSet<IncubatorBooking> IncubatorBookings => Set<IncubatorBooking>();

    // Post-Discharge Follow-up module
    public DbSet<FollowUpPlan> FollowUpPlans => Set<FollowUpPlan>();
    public DbSet<FollowUpQuestion> FollowUpQuestions => Set<FollowUpQuestion>();
    public DbSet<FollowUpResponse> FollowUpResponses => Set<FollowUpResponse>();
    public DbSet<FollowUpAnswer> FollowUpAnswers => Set<FollowUpAnswer>();
    public DbSet<RiskAlert> RiskAlerts => Set<RiskAlert>();
    public DbSet<MedicationLog> MedicationLogs => Set<MedicationLog>();
    public DbSet<PatientQrCode> PatientQrCodes => Set<PatientQrCode>();

    // Pharmacy module
    public DbSet<MedicineCategory> MedicineCategories => Set<MedicineCategory>();
    public DbSet<Medicine> Medicines => Set<Medicine>();
    public DbSet<PharmacyOrder> PharmacyOrders => Set<PharmacyOrder>();
    public DbSet<PharmacyOrderItem> PharmacyOrderItems => Set<PharmacyOrderItem>();
    public DbSet<MedicineStockLog> MedicineStockLogs => Set<MedicineStockLog>();

    protected override void OnModelCreating(ModelBuilder builder)

    {
        base.OnModelCreating(builder);

        // ────── ApplicationUser ──────
        builder.Entity<ApplicationUser>(b =>
        {
            b.Property(u => u.FullName).IsRequired().HasMaxLength(200);
            b.Property(u => u.AvatarUrl).HasMaxLength(2048);
        });

        // ────── Doctor ──────
        builder.Entity<Doctor>(b =>
        {
            b.HasKey(d => d.DoctorId);
            b.Property(d => d.Specialization).IsRequired().HasMaxLength(150);
            b.Property(d => d.PhoneNumber).IsRequired().HasMaxLength(30);

            // Doctor ↔ User: Restrict so deleting an Identity user does NOT
            // chain-cascade through Doctor → Patient → many children.
            b.HasOne(d => d.User)
                .WithOne(u => u.Doctor)
                .HasForeignKey<Doctor>(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // ────── Patient ──────
        builder.Entity<Patient>(b =>
        {
            b.HasKey(p => p.PatientId);
            b.Property(p => p.Diagnosis).HasMaxLength(2000);
            b.Property(p => p.PhoneNumber).IsRequired().HasMaxLength(30);
            b.Property(p => p.ConditionLevel).HasConversion<int>();

            // Patient ↔ User: Restrict (clinical data must outlive a user row).
            b.HasOne(p => p.User)
                .WithOne(u => u.Patient)
                .HasForeignKey<Patient>(p => p.UserId)
                .OnDelete(DeleteBehavior.Restrict);

            // Patient → Doctor (assigned doctor): Restrict (a doctor with
            // active patients cannot be deleted).
            b.HasOne(p => p.Doctor)
                .WithMany(d => d.Patients)
                .HasForeignKey(p => p.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(p => p.NextFollowUpAt);
        });

        // ────── FamilyMember ──────
        builder.Entity<FamilyMember>(b =>
        {
            b.HasKey(f => f.FamilyMemberId);
            b.Property(f => f.PhoneNumber).IsRequired().HasMaxLength(30);

            b.HasOne(f => f.User)
                .WithOne(u => u.FamilyMember)
                .HasForeignKey<FamilyMember>(f => f.UserId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(f => f.Patient)
                .WithMany(p => p.FamilyMembers)
                .HasForeignKey(f => f.PatientId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // ────── FollowUpRecord ──────
        builder.Entity<FollowUpRecord>(b =>
        {
            b.ToTable(DatabaseTableNames.FollowUpRecords);
            b.HasKey(r => r.RecordId);
            b.Property(r => r.Notes).HasMaxLength(4000);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(r => r.Doctor)
                .WithMany()
                .HasForeignKey(r => r.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // ────── SymptomReport ──────
        builder.Entity<SymptomReport>(b =>
        {
            b.HasKey(s => s.ReportId);
            b.Property(s => s.Description).IsRequired().HasMaxLength(2000);

            b.HasOne(s => s.Patient)
                .WithMany()
                .HasForeignKey(s => s.PatientId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        builder.Entity<MedicalChatSession>(b =>
        {
            b.HasKey(s => s.Id);
            b.Property(s => s.Title).IsRequired().HasMaxLength(200);
            b.Property(s => s.LatestSeverity).HasMaxLength(20);
            b.Property(s => s.PrimarySpecialty).HasMaxLength(150);

            b.HasOne(s => s.Patient)
                .WithMany(p => p.MedicalChatSessions)
                .HasForeignKey(s => s.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(s => new { s.PatientId, s.UpdatedAt });
            b.HasIndex(s => s.IsClosed);
        });

        builder.Entity<MedicalChatMessage>(b =>
        {
            b.HasKey(m => m.Id);
            b.Property(m => m.SenderRole).IsRequired().HasMaxLength(20);
            b.Property(m => m.Content).IsRequired().HasMaxLength(4000);
            b.Property(m => m.Severity).HasMaxLength(20);
            b.Property(m => m.SuggestedSpecialty).HasMaxLength(150);
            b.Property(m => m.EmergencyAdvice).HasMaxLength(1000);

            b.HasOne(m => m.Session)
                .WithMany(s => s.Messages)
                .HasForeignKey(m => m.SessionId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(m => new { m.SessionId, m.CreatedAt });
        });

        // ────── Message ──────
        builder.Entity<Message>(b =>
        {
            b.HasKey(m => m.MessageId);
            b.Property(m => m.Content).IsRequired().HasMaxLength(4000);

            b.HasOne(m => m.Sender)
                .WithMany()
                .HasForeignKey(m => m.SenderId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(m => m.Receiver)
                .WithMany()
                .HasForeignKey(m => m.ReceiverId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // ────── Appointment ──────
        builder.Entity<Appointment>(b =>
        {
            b.HasKey(a => a.AppointmentId);
            b.Property(a => a.Notes).HasMaxLength(2000);
            b.Property(a => a.Status).HasConversion<int>();

            b.HasOne(a => a.Doctor)
                .WithMany(d => d.Appointments)
                .HasForeignKey(a => a.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(a => a.Patient)
                .WithMany(p => p.Appointments)
                .HasForeignKey(a => a.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(a => new { a.PatientId, a.ScheduledAt });
        });

        // ────── Prescription ──────
        builder.Entity<Prescription>(b =>
        {
            b.HasKey(p => p.PrescriptionId);
            b.Property(p => p.Notes).HasMaxLength(4000);

            b.HasOne(p => p.Doctor)
                .WithMany(d => d.Prescriptions)
                .HasForeignKey(p => p.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(p => p.Patient)
                .WithMany(p => p.Prescriptions)
                .HasForeignKey(p => p.PatientId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // ────── MedicationSchedule (owned by Prescription) ──────
        builder.Entity<MedicationSchedule>(b =>
        {
            b.HasKey(m => m.MedicationScheduleId);
            b.Property(m => m.MedicineName).IsRequired().HasMaxLength(200);
            b.Property(m => m.DosageAmount).IsRequired().HasMaxLength(100);
            b.Property(m => m.Notes).HasMaxLength(1000);

            // Single owning parent → Cascade is safe (no second path).
            b.HasOne(m => m.Prescription)
                .WithMany(p => p.Medications)
                .HasForeignKey(m => m.PrescriptionId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // ────── MedicationDose (owned by MedicationSchedule) ──────
        builder.Entity<MedicationDose>(b =>
        {
            b.HasKey(d => d.MedicationDoseId);

            // Owning parent → Cascade.
            b.HasOne(d => d.MedicationSchedule)
                .WithMany(s => s.Doses)
                .HasForeignKey(d => d.MedicationScheduleId)
                .OnDelete(DeleteBehavior.Cascade);

            // Secondary lookup to Patient must NOT cascade (would create a
            // second cascade path Patient → MedicationDose).
            b.HasOne(d => d.Patient)
                .WithMany()
                .HasForeignKey(d => d.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(d => new { d.ReminderSent, d.ScheduledAt });
        });

        // ────── Notification ──────
        builder.Entity<Notification>(b =>
        {
            b.HasKey(n => n.NotificationId);
            b.Property(n => n.Title).IsRequired().HasMaxLength(200);
            b.Property(n => n.Body).IsRequired().HasMaxLength(2000);
            b.Property(n => n.PayloadJson).HasMaxLength(4000);
            b.Property(n => n.Type).HasConversion<int>();
            b.Property(n => n.Channel).HasConversion<int>();
            b.Ignore(n => n.IsRead);

            // Restrict so User → (Doctor|Patient|FamilyMember) → Notification
            // does not become a second cascade path into Notification.
            b.HasOne(n => n.Recipient)
                .WithMany()
                .HasForeignKey(n => n.RecipientUserId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(n => new { n.RecipientUserId, n.CreatedAt });
        });

        // Demo payment methods. Only brand + last four digits are stored.
        builder.Entity<PaymentMethod>(b =>
        {
            b.HasKey(p => p.Id);
            b.Property(p => p.UserId).IsRequired().HasMaxLength(450);
            b.Property(p => p.CardHolderName).IsRequired().HasMaxLength(200);
            b.Property(p => p.CardBrand).IsRequired().HasMaxLength(50);
            b.Property(p => p.Last4).IsRequired().HasMaxLength(4);

            b.HasOne(p => p.User)
                .WithMany()
                .HasForeignKey(p => p.UserId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(p => new { p.UserId, p.CreatedAt });
            b.HasIndex(p => new { p.UserId, p.IsDefault });
        });

        builder.Entity<SupportTicket>(b =>
        {
            b.HasKey(t => t.Id);
            b.Property(t => t.UserId).IsRequired().HasMaxLength(450);
            b.Property(t => t.Subject).IsRequired().HasMaxLength(200);
            b.Property(t => t.Message).IsRequired().HasMaxLength(4000);
            b.Property(t => t.Status).HasConversion<int>();

            b.HasOne(t => t.User)
                .WithMany()
                .HasForeignKey(t => t.UserId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(t => new { t.UserId, t.CreatedAt });
            b.HasIndex(t => t.Status);
        });

        // ────── PatientResponse ──────
        builder.Entity<PatientResponse>(b =>
        {
            b.HasKey(r => r.PatientResponseId);
            b.Property(r => r.Comment).HasMaxLength(2000);
            b.Property(r => r.Status).HasConversion<int>();

            // Restrict (Patient is reachable from User via Patient.UserId,
            // and Notification → PatientResponse already exists; cascading
            // through Patient would create multiple cascade paths).
            b.HasOne(r => r.Patient)
                .WithMany(p => p.Responses)
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            // SetNull so deleting a follow-up notification preserves the
            // historical response row.
            b.HasOne(r => r.FollowUpNotification)
                .WithMany()
                .HasForeignKey(r => r.FollowUpNotificationId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // ────── EmergencyAlert ──────
        builder.Entity<EmergencyAlert>(b =>
        {
            b.HasKey(e => e.EmergencyAlertId);
            b.Property(e => e.Reason).IsRequired().HasMaxLength(500);

            b.HasOne(e => e.Patient)
                .WithMany()
                .HasForeignKey(e => e.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(e => new { e.Acknowledged, e.RaisedAt });
        });

        // ────── Emergency Response & Triage System ──────
        builder.Entity<Emergency>(b =>
        {
            b.ToTable(DatabaseTableNames.Emergencies);
            b.HasKey(e => e.EmergencyId);
            b.Property(e => e.EmergencyId).HasDefaultValueSql("newid()");
            b.Property(e => e.TriageLevel).HasConversion<int>();
            b.Property(e => e.Status).HasConversion<int>();
            b.Property(e => e.Reason).IsRequired().HasMaxLength(500);
            b.Property(e => e.TriggeredByUserId).HasMaxLength(450);
            b.Property(e => e.AcknowledgedByUserId).HasMaxLength(450);
            b.Property(e => e.ResolvedByUserId).HasMaxLength(450);
            b.Property(e => e.ResolutionNotes).HasMaxLength(2000);

            b.HasOne(e => e.Patient)
                .WithMany()
                .HasForeignKey(e => e.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(e => e.AssignedDoctor)
                .WithMany()
                .HasForeignKey(e => e.AssignedDoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(e => new { e.Status, e.TriageLevel, e.TriggeredAt });
            b.HasIndex(e => new { e.PatientId, e.Status });
            b.HasIndex(e => e.AssignedDoctorId);
        });

        builder.Entity<EmergencyLog>(b =>
        {
            b.ToTable(DatabaseTableNames.EmergencyLogs);
            b.HasKey(l => l.EmergencyLogId);
            b.Property(l => l.Action).HasConversion<int>();
            b.Property(l => l.FromStatus).HasConversion<int>();
            b.Property(l => l.ToStatus).HasConversion<int>();
            b.Property(l => l.ActorUserId).HasMaxLength(450);
            b.Property(l => l.Note).HasMaxLength(2000);

            b.HasOne(l => l.Emergency)
                .WithMany(e => e.Logs)
                .HasForeignKey(l => l.EmergencyId)
                .OnDelete(DeleteBehavior.Cascade);

            b.HasIndex(l => new { l.EmergencyId, l.CreatedAt });
        });

        // Patient records module
        builder.Entity<MedicalHistoryRecord>(b =>
        {
            b.HasKey(r => r.Id);
            b.Property(r => r.Title).IsRequired().HasMaxLength(200);
            b.Property(r => r.Description).IsRequired().HasMaxLength(4000);
            b.Property(r => r.Diagnosis).IsRequired().HasMaxLength(1000);
            b.Property(r => r.DoctorName).HasMaxLength(200);
            b.Property(r => r.Notes).HasMaxLength(4000);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(r => new { r.PatientId, r.VisitDate });
        });

        builder.Entity<LabResult>(b =>
        {
            b.HasKey(r => r.Id);
            b.Property(r => r.TestName).IsRequired().HasMaxLength(200);
            b.Property(r => r.ResultValue).IsRequired().HasMaxLength(200);
            b.Property(r => r.Unit).HasMaxLength(50);
            b.Property(r => r.ReferenceRange).HasMaxLength(200);
            b.Property(r => r.Status).HasConversion<int>();
            b.Property(r => r.LabName).HasMaxLength(200);
            b.Property(r => r.Notes).HasMaxLength(2000);
            b.Property(r => r.AttachmentUrl).HasMaxLength(2048);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(r => new { r.PatientId, r.TestDate });
            b.HasIndex(r => r.Status);
        });

        builder.Entity<AllergyRecord>(b =>
        {
            b.HasKey(r => r.Id);
            b.Property(r => r.Allergen).IsRequired().HasMaxLength(200);
            b.Property(r => r.Reaction).IsRequired().HasMaxLength(1000);
            b.Property(r => r.Severity).HasConversion<int>();
            b.Property(r => r.Notes).HasMaxLength(2000);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(r => new { r.PatientId, r.RecordedAt });
            b.HasIndex(r => r.Severity);
        });

        builder.Entity<VitalSignRecord>(b =>
        {
            b.HasKey(r => r.Id);
            b.Property(r => r.Temperature).HasPrecision(5, 2);
            b.Property(r => r.OxygenSaturation).HasPrecision(5, 2);
            b.Property(r => r.Weight).HasPrecision(8, 2);
            b.Property(r => r.Height).HasPrecision(8, 2);
            b.Property(r => r.Notes).HasMaxLength(2000);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(r => new { r.PatientId, r.RecordedAt });
        });

        builder.Entity<PatientDocument>(b =>
        {
            b.HasKey(r => r.Id);
            b.Property(r => r.Title).IsRequired().HasMaxLength(200);
            b.Property(r => r.DocumentType).HasConversion<int>();
            b.Property(r => r.FileName).IsRequired().HasMaxLength(260);
            b.Property(r => r.FileUrl).IsRequired().HasMaxLength(2048);
            b.Property(r => r.UploadedByUserId).HasMaxLength(450);
            b.Property(r => r.Notes).HasMaxLength(2000);

            b.HasOne(r => r.Patient)
                .WithMany()
                .HasForeignKey(r => r.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasOne(r => r.UploadedByUser)
                .WithMany()
                .HasForeignKey(r => r.UploadedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            b.HasIndex(r => new { r.PatientId, r.UploadedAt });
            b.HasIndex(r => r.DocumentType);
        });

        // ────── Post-Discharge Follow-up module ──────
        builder.ConfigureFollowUpModule();
        builder.ConfigurePharmacyModule();
        builder.ConfigureMedicalEncyclopediaModule();
        builder.ConfigureBloodBankModule();
        builder.ConfigureCriticalCareModule();
    }
}
