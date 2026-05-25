using System;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using SPFS.Infrastructure.Persistence;

#nullable disable

namespace SPFS.Infrastructure.Persistence.Migrations
{
    [DbContext(typeof(AppDbContext))]
    [Migration("20260511120000_AddMedicalEncyclopediaModule")]
    public partial class AddMedicalEncyclopediaModule : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "MedicalArticleCategories",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    NameEn = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    DescriptionEn = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    DescriptionAr = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalArticleCategories", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "MedicalArticles",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Title = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    Summary = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    Content = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    CategoryId = table.Column<int>(type: "int", nullable: false),
                    AuthorDoctorId = table.Column<int>(type: "int", nullable: true),
                    CoverImageUrl = table.Column<string>(type: "nvarchar(2048)", maxLength: 2048, nullable: true),
                    Tags = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    IsPublished = table.Column<bool>(type: "bit", nullable: false),
                    PublishedAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    ViewCount = table.Column<int>(type: "int", nullable: false),
                    IsDeleted = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalArticles", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalArticles_Doctors_AuthorDoctorId",
                        column: x => x.AuthorDoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicalArticles_MedicalArticleCategories_CategoryId",
                        column: x => x.CategoryId,
                        principalTable: "MedicalArticleCategories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticleCategories_IsActive",
                table: "MedicalArticleCategories",
                column: "IsActive");

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticleCategories_NameEn",
                table: "MedicalArticleCategories",
                column: "NameEn");

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticles_AuthorDoctorId_CreatedAt",
                table: "MedicalArticles",
                columns: new[] { "AuthorDoctorId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticles_CategoryId_IsPublished_IsDeleted",
                table: "MedicalArticles",
                columns: new[] { "CategoryId", "IsPublished", "IsDeleted" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticles_IsPublished_IsDeleted_PublishedAt",
                table: "MedicalArticles",
                columns: new[] { "IsPublished", "IsDeleted", "PublishedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalArticles_Title",
                table: "MedicalArticles",
                column: "Title");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(name: "MedicalArticles");
            migrationBuilder.DropTable(name: "MedicalArticleCategories");
        }
    }
}
