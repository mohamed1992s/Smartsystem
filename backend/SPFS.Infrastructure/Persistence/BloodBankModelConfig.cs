using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

public static class BloodBankModelConfig
{
    public static void ConfigureBloodBankModule(this ModelBuilder b)
    {
        b.Entity<BloodInventory>(e =>
        {
            e.ToTable(DatabaseTableNames.BloodInventories);
            e.HasKey(x => x.Id);
            e.Property(x => x.BloodType).IsRequired().HasMaxLength(3);
            e.Property(x => x.UpdatedByUserId).HasMaxLength(450);

            e.HasOne(x => x.UpdatedByUser)
                .WithMany()
                .HasForeignKey(x => x.UpdatedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => x.BloodType).IsUnique();
            e.HasIndex(x => x.AvailableUnits);
        });

        b.Entity<BloodDonation>(e =>
        {
            e.ToTable(DatabaseTableNames.BloodDonations);
            e.HasKey(x => x.Id);
            e.Property(x => x.DonorName).IsRequired().HasMaxLength(200);
            e.Property(x => x.DonorPhone).HasMaxLength(30);
            e.Property(x => x.DonorBloodType).IsRequired().HasMaxLength(3);
            e.Property(x => x.Notes).HasMaxLength(1000);
            e.Property(x => x.CreatedByUserId).HasMaxLength(450);

            e.HasOne(x => x.CreatedByUser)
                .WithMany()
                .HasForeignKey(x => x.CreatedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.DonorBloodType, x.DonationDate });
            e.HasIndex(x => x.CreatedByUserId);
        });

        b.Entity<BloodRequest>(e =>
        {
            e.ToTable(DatabaseTableNames.BloodRequests);
            e.HasKey(x => x.Id);
            e.Property(x => x.RequestedBloodType).IsRequired().HasMaxLength(3);
            e.Property(x => x.Reason).IsRequired().HasMaxLength(1000);
            e.Property(x => x.Urgency).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.RejectionReason).HasMaxLength(1000);
            e.Property(x => x.ReviewedByUserId).HasMaxLength(450);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.ReviewedByUser)
                .WithMany()
                .HasForeignKey(x => x.ReviewedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.CreatedAt });
            e.HasIndex(x => new { x.DoctorId, x.CreatedAt });
            e.HasIndex(x => new { x.Status, x.Urgency, x.CreatedAt });
            e.HasIndex(x => x.RequestedBloodType);
        });

        b.Entity<BloodInventoryLog>(e =>
        {
            e.ToTable(DatabaseTableNames.BloodInventoryLogs);
            e.HasKey(x => x.Id);
            e.Property(x => x.BloodType).IsRequired().HasMaxLength(3);
            e.Property(x => x.ChangeType).HasConversion<int>();
            e.Property(x => x.Reason).HasMaxLength(1000);
            e.Property(x => x.CreatedByUserId).HasMaxLength(450);

            e.HasOne(x => x.BloodInventory)
                .WithMany(i => i.Logs)
                .HasForeignKey(x => x.BloodInventoryId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.CreatedByUser)
                .WithMany()
                .HasForeignKey(x => x.CreatedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.BloodInventoryId, x.CreatedAt });
            e.HasIndex(x => x.BloodType);
        });
    }
}
