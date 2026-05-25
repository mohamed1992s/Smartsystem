using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

public static class CriticalCareModelConfig
{
    public static void ConfigureCriticalCareModule(this ModelBuilder b)
    {
        b.Entity<IcuRoom>(e =>
        {
            e.ToTable(DatabaseTableNames.IcuRooms);
            e.HasKey(x => x.Id);
            e.Property(x => x.RoomNumber).IsRequired().HasMaxLength(50);
            e.Property(x => x.BedNumber).HasMaxLength(50);
            e.Property(x => x.IcuType).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.Notes).HasMaxLength(2000);
            e.Property(x => x.PricePerDay).HasPrecision(18, 2);

            e.HasOne(x => x.CurrentPatient)
                .WithMany()
                .HasForeignKey(x => x.CurrentPatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => x.RoomNumber).IsUnique();
            e.HasIndex(x => new { x.Status, x.IcuType });
        });

        b.Entity<IcuBooking>(e =>
        {
            e.ToTable(DatabaseTableNames.IcuBookings);
            e.HasKey(x => x.Id);
            e.Property(x => x.RequestedByUserId).IsRequired().HasMaxLength(450);
            e.Property(x => x.Reason).IsRequired().HasMaxLength(1000);
            e.Property(x => x.Urgency).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.RejectionReason).HasMaxLength(1000);

            e.HasOne(x => x.IcuRoom)
                .WithMany(r => r.Bookings)
                .HasForeignKey(x => x.IcuRoomId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.RequestedByUser)
                .WithMany()
                .HasForeignKey(x => x.RequestedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.CreatedAt });
            e.HasIndex(x => new { x.DoctorId, x.CreatedAt });
            e.HasIndex(x => new { x.Status, x.Urgency, x.CreatedAt });
            e.HasIndex(x => x.IcuRoomId);
        });

        b.Entity<NeonatalIncubator>(e =>
        {
            e.ToTable(DatabaseTableNames.NeonatalIncubators);
            e.HasKey(x => x.Id);
            e.Property(x => x.IncubatorNumber).IsRequired().HasMaxLength(50);
            e.Property(x => x.RoomNumber).IsRequired().HasMaxLength(50);
            e.Property(x => x.IncubatorType).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.WeightRange).HasMaxLength(100);
            e.Property(x => x.Notes).HasMaxLength(2000);
            e.Property(x => x.PricePerDay).HasPrecision(18, 2);

            e.HasOne(x => x.CurrentPatient)
                .WithMany()
                .HasForeignKey(x => x.CurrentPatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => x.IncubatorNumber).IsUnique();
            e.HasIndex(x => new { x.Status, x.IncubatorType });
        });

        b.Entity<IncubatorBooking>(e =>
        {
            e.ToTable(DatabaseTableNames.IncubatorBookings);
            e.HasKey(x => x.Id);
            e.Property(x => x.RequestedByUserId).IsRequired().HasMaxLength(450);
            e.Property(x => x.BabyName).HasMaxLength(200);
            e.Property(x => x.BabyWeight).HasPrecision(8, 2);
            e.Property(x => x.Reason).IsRequired().HasMaxLength(1000);
            e.Property(x => x.Urgency).HasConversion<int>();
            e.Property(x => x.Status).HasConversion<int>();
            e.Property(x => x.RejectionReason).HasMaxLength(1000);

            e.HasOne(x => x.Incubator)
                .WithMany(i => i.Bookings)
                .HasForeignKey(x => x.IncubatorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Patient)
                .WithMany()
                .HasForeignKey(x => x.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.Doctor)
                .WithMany()
                .HasForeignKey(x => x.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.RequestedByUser)
                .WithMany()
                .HasForeignKey(x => x.RequestedByUserId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.PatientId, x.CreatedAt });
            e.HasIndex(x => new { x.DoctorId, x.CreatedAt });
            e.HasIndex(x => new { x.Status, x.Urgency, x.CreatedAt });
            e.HasIndex(x => x.IncubatorId);
        });
    }
}
