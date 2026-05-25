using System;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using SPFS.Infrastructure.Persistence;

#nullable disable

namespace SPFS.Infrastructure.Persistence.Migrations
{
    [DbContext(typeof(AppDbContext))]
    [Migration("20260519123000_AddPatientMedicalChatbot")]
    public partial class AddPatientMedicalChatbot : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "MedicalChatSessions",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    Title = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    LatestSeverity = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: true),
                    PrimarySpecialty = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    IsClosed = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalChatSessions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalChatSessions_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "MedicalChatMessages",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    SessionId = table.Column<int>(type: "int", nullable: false),
                    SenderRole = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Content = table.Column<string>(type: "nvarchar(4000)", maxLength: 4000, nullable: false),
                    Severity = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: true),
                    SuggestedSpecialty = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    EmergencyAdvice = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalChatMessages", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalChatMessages_MedicalChatSessions_SessionId",
                        column: x => x.SessionId,
                        principalTable: "MedicalChatSessions",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatMessages_SessionId_CreatedAt",
                table: "MedicalChatMessages",
                columns: new[] { "SessionId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatSessions_IsClosed",
                table: "MedicalChatSessions",
                column: "IsClosed");

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatSessions_PatientId_UpdatedAt",
                table: "MedicalChatSessions",
                columns: new[] { "PatientId", "UpdatedAt" });
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(name: "MedicalChatMessages");
            migrationBuilder.DropTable(name: "MedicalChatSessions");
        }
    }
}
