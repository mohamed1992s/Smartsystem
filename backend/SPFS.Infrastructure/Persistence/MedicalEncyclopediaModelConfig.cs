using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;

namespace SPFS.Infrastructure.Persistence;

public static class MedicalEncyclopediaModelConfig
{
    public static void ConfigureMedicalEncyclopediaModule(this ModelBuilder b)
    {
        b.Entity<MedicalArticleCategory>(e =>
        {
            e.ToTable(DatabaseTableNames.MedicalArticleCategories);
            e.HasKey(x => x.Id);
            e.Property(x => x.NameEn).IsRequired().HasMaxLength(150);
            e.Property(x => x.NameAr).HasMaxLength(150);
            e.Property(x => x.DescriptionEn).HasMaxLength(1000);
            e.Property(x => x.DescriptionAr).HasMaxLength(1000);

            e.HasIndex(x => x.IsActive);
            e.HasIndex(x => x.NameEn);
        });

        b.Entity<MedicalArticle>(e =>
        {
            e.ToTable(DatabaseTableNames.MedicalArticles);
            e.HasKey(x => x.Id);
            e.Property(x => x.Title).IsRequired().HasMaxLength(200);
            e.Property(x => x.Summary).HasMaxLength(1000);
            e.Property(x => x.Content).IsRequired();
            e.Property(x => x.CoverImageUrl).HasMaxLength(2048);
            e.Property(x => x.Tags).HasMaxLength(1000);

            e.HasOne(x => x.Category)
                .WithMany(c => c.MedicalArticles)
                .HasForeignKey(x => x.CategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasOne(x => x.AuthorDoctor)
                .WithMany(d => d.MedicalArticles)
                .HasForeignKey(x => x.AuthorDoctorId)
                .OnDelete(DeleteBehavior.Restrict);

            e.HasIndex(x => new { x.IsPublished, x.IsDeleted, x.PublishedAt });
            e.HasIndex(x => new { x.CategoryId, x.IsPublished, x.IsDeleted });
            e.HasIndex(x => new { x.AuthorDoctorId, x.CreatedAt });
            e.HasIndex(x => x.Title);
        });
    }
}
