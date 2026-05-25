using System;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using SPFS.Infrastructure.Persistence;

#nullable disable

namespace SPFS.Infrastructure.Persistence.Migrations
{
    [DbContext(typeof(AppDbContext))]
    [Migration("20260519120000_RemoveMedicalChatModule")]
    public partial class RemoveMedicalChatModule : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(
                "IF OBJECT_ID(N'[MedicalChatAlerts]', N'U') IS NOT NULL DROP TABLE [MedicalChatAlerts];");
            migrationBuilder.Sql(
                "IF OBJECT_ID(N'[MedicalChatMessages]', N'U') IS NOT NULL DROP TABLE [MedicalChatMessages];");
            migrationBuilder.Sql(
                "IF OBJECT_ID(N'[MedicalChatConversations]', N'U') IS NOT NULL DROP TABLE [MedicalChatConversations];");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "MedicalChatConversations",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    DoctorId = table.Column<int>(type: "int", nullable: true),
                    Title = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    Summary = table.Column<string>(type: "nvarchar(4000)", maxLength: 4000, nullable: true),
                    PrimarySpecialty = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    LatestSeverity = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: true),
                    Status = table.Column<int>(type: "int", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalChatConversations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalChatConversations_Doctors_DoctorId",
                        column: x => x.DoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicalChatConversations_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "MedicalChatAlerts",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    DoctorId = table.Column<int>(type: "int", nullable: true),
                    ConversationId = table.Column<int>(type: "int", nullable: false),
                    Severity = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Specialty = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    PatientMessage = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: false),
                    AssistantSummary = table.Column<string>(type: "nvarchar(4000)", maxLength: 4000, nullable: false),
                    IsRead = table.Column<bool>(type: "bit", nullable: false),
                    IsReviewed = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    ReviewedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalChatAlerts", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalChatAlerts_Doctors_DoctorId",
                        column: x => x.DoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicalChatAlerts_MedicalChatConversations_ConversationId",
                        column: x => x.ConversationId,
                        principalTable: "MedicalChatConversations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicalChatAlerts_Patients_PatientId",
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
                    ConversationId = table.Column<int>(type: "int", nullable: false),
                    SenderRole = table.Column<int>(type: "int", nullable: false),
                    Content = table.Column<string>(type: "nvarchar(4000)", maxLength: 4000, nullable: false),
                    Severity = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: true),
                    SuggestedSpecialty = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    RawModelJson = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicalChatMessages", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MedicalChatMessages_MedicalChatConversations_ConversationId",
                        column: x => x.ConversationId,
                        principalTable: "MedicalChatConversations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatAlerts_ConversationId_CreatedAt",
                table: "MedicalChatAlerts",
                columns: new[] { "ConversationId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatAlerts_DoctorId_IsReviewed_CreatedAt",
                table: "MedicalChatAlerts",
                columns: new[] { "DoctorId", "IsReviewed", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatAlerts_PatientId_CreatedAt",
                table: "MedicalChatAlerts",
                columns: new[] { "PatientId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatConversations_DoctorId_UpdatedAt",
                table: "MedicalChatConversations",
                columns: new[] { "DoctorId", "UpdatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatConversations_PatientId_UpdatedAt",
                table: "MedicalChatConversations",
                columns: new[] { "PatientId", "UpdatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatConversations_Status",
                table: "MedicalChatConversations",
                column: "Status");

            migrationBuilder.CreateIndex(
                name: "IX_MedicalChatMessages_ConversationId_CreatedAt",
                table: "MedicalChatMessages",
                columns: new[] { "ConversationId", "CreatedAt" });
        }
    }
}
