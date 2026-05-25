using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

public static class PharmacyModelConfig
{
    public static void ConfigurePharmacyModule(this ModelBuilder b)
    {
        b.Entity<MedicineCategory>(e =>
        {
            e.ToTable(DatabaseTableNames.MedicineCategories);
            e.HasKey(x => x.Id);
            e.Property(x => x.NameEn).IsRequired().HasMaxLength(150);
            e.Property(x => x.NameAr).HasMaxLength(150);
            e.Property(x => x.DescriptionEn).HasMaxLength(1000);
            e.Property(x => x.DescriptionAr).HasMaxLength(1000);
            e.HasIndex(x => x.IsActive);
        });

        b.Entity<Medicine>(e =>
        {
            e.ToTable(DatabaseTableNames.Medicines);
            e.HasKey(x => x.Id);
            e.Property(x => x.NameEn).IsRequired().HasMaxLength(200);
            e.Property(x => x.NameAr).HasMaxLength(200);
            e.Property(x => x.DescriptionEn).HasMaxLength(2000);
            e.Property(x => x.DescriptionAr).HasMaxLength(2000);
            e.Property(x => x.DosageForm).IsRequired().HasMaxLength(80);
            e.Property(x => x.Strength).HasMaxLength(80);
            e.Property(x => x.Manufacturer).HasMaxLength(200);
            e.Property(x => x.Price).HasPrecision(18, 2);

            e.HasOne(x => x.Category)
                .WithMany(c => c.Medicines)
                .HasForeignKey(x => x.CategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => x.CategoryId);
            e.HasIndex(x => new { x.IsActive, x.StockQuantity });
            e.HasIndex(x => x.NameEn);
            e.HasIndex(x => x.NameAr);
        });

        b.Entity<PharmacyOrder>(e =>
        {
            e.ToTable(DatabaseTableNames.PharmacyOrders);
            e.HasKey(x => x.Id);
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.TotalPrice).HasPrecision(18, 2);
            e.Property(x => x.Notes).HasMaxLength(2000);
            e.Property(x => x.RejectionReason).HasMaxLength(1000);

            e.HasOne(x => x.Patient)
                .WithMany(p => p.PharmacyOrders)
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Prescription)
                .WithMany()
                .HasForeignKey(x => x.PrescriptionId)
                .OnDelete(DeleteBehavior.SetNull);

            e.HasIndex(x => new { x.PatientId, x.CreatedAt });
            e.HasIndex(x => new { x.Status, x.CreatedAt });
            e.HasIndex(x => x.DoctorId);
            e.HasIndex(x => x.PrescriptionId);
        });

        b.Entity<PharmacyOrderItem>(e =>
        {
            e.ToTable(DatabaseTableNames.PharmacyOrderItems);
            e.HasKey(x => x.Id);
            e.Property(x => x.UnitPrice).HasPrecision(18, 2);
            e.Property(x => x.TotalPrice).HasPrecision(18, 2);

            e.HasOne(x => x.PharmacyOrder)
                .WithMany(o => o.Items)
                .HasForeignKey(x => x.PharmacyOrderId)
                .OnDelete(DeleteBehavior.Cascade);

            e.HasOne(x => x.Medicine)
                .WithMany(m => m.PharmacyOrderItems)
                .HasForeignKey(x => x.MedicineId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => x.PharmacyOrderId);
            e.HasIndex(x => x.MedicineId);
        });

        b.Entity<MedicineStockLog>(e =>
        {
            e.ToTable(DatabaseTableNames.MedicineStockLogs);
            e.HasKey(x => x.Id);
            e.Property(x => x.ChangeType).HasConversion<int>();
            e.Property(x => x.Reason).HasMaxLength(500);
            e.Property(x => x.CreatedByUserId).HasMaxLength(450);

            e.HasOne(x => x.Medicine)
                .WithMany(m => m.StockLogs)
                .HasForeignKey(x => x.MedicineId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.CreatedByUser)
                .WithMany()
                .HasForeignKey(x => x.CreatedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.MedicineId, x.CreatedAt });
            e.HasIndex(x => x.CreatedByUserId);
        });
    }
}
