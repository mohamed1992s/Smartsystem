using System;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using SPFS.Infrastructure.Persistence;

#nullable disable

namespace SPFS.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    [DbContext(typeof(AppDbContext))]
    [Migration("20260430094500_AddPostDischargeFollowUpModuleTables")]
    public partial class AddPostDischargeFollowUpModuleTables : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "FollowUpPlans",
                columns: table => new
                {
                    FollowUpPlanId = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    DoctorId = table.Column<int>(type: "int", nullable: false),
                    RiskLevel = table.Column<int>(type: "int", nullable: false),
                    DurationDays = table.Column<int>(type: "int", nullable: false),
                    StartDate = table.Column<DateTime>(type: "datetime2", nullable: false),
                    EndDate = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    NextPromptAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    LastPromptAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    Notes = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FollowUpPlans", x => x.FollowUpPlanId);
                    table.ForeignKey(
                        name: "FK_FollowUpPlans_Doctors_DoctorId",
                        column: x => x.DoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FollowUpPlans_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "MedicationLogs",
                columns: table => new
                {
                    MedicationLogId = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    MedicationScheduleId = table.Column<int>(type: "int", nullable: false),
                    MedicationDoseId = table.Column<long>(type: "bigint", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    ActedAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    Notes = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MedicationLogs", x => x.MedicationLogId);
                    table.ForeignKey(
                        name: "FK_MedicationLogs_MedicationDoses_MedicationDoseId",
                        column: x => x.MedicationDoseId,
                        principalTable: "MedicationDoses",
                        principalColumn: "MedicationDoseId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicationLogs_MedicationSchedules_MedicationScheduleId",
                        column: x => x.MedicationScheduleId,
                        principalTable: "MedicationSchedules",
                        principalColumn: "MedicationScheduleId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_MedicationLogs_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "PatientQrCodes",
                columns: table => new
                {
                    PatientQrCodeId = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    TokenHash = table.Column<string>(type: "nvarchar(128)", maxLength: 128, nullable: false),
                    Nonce = table.Column<string>(type: "nvarchar(64)", maxLength: 64, nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    ExpiresAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    Revoked = table.Column<bool>(type: "bit", nullable: false),
                    RevokedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PatientQrCodes", x => x.PatientQrCodeId);
                    table.ForeignKey(
                        name: "FK_PatientQrCodes_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "FollowUpQuestions",
                columns: table => new
                {
                    FollowUpQuestionId = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FollowUpPlanId = table.Column<int>(type: "int", nullable: false),
                    Code = table.Column<string>(type: "nvarchar(64)", maxLength: 64, nullable: false),
                    Text = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: false),
                    SortOrder = table.Column<int>(type: "int", nullable: false),
                    IsRequired = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FollowUpQuestions", x => x.FollowUpQuestionId);
                    table.ForeignKey(
                        name: "FK_FollowUpQuestions_FollowUpPlans_FollowUpPlanId",
                        column: x => x.FollowUpPlanId,
                        principalTable: "FollowUpPlans",
                        principalColumn: "FollowUpPlanId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "FollowUpResponses",
                columns: table => new
                {
                    FollowUpResponseId = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FollowUpPlanId = table.Column<int>(type: "int", nullable: false),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    RiskScore = table.Column<int>(type: "int", nullable: false),
                    RiskLevel = table.Column<int>(type: "int", nullable: false),
                    Comment = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true),
                    SubmittedByFamily = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FollowUpResponses", x => x.FollowUpResponseId);
                    table.ForeignKey(
                        name: "FK_FollowUpResponses_FollowUpPlans_FollowUpPlanId",
                        column: x => x.FollowUpPlanId,
                        principalTable: "FollowUpPlans",
                        principalColumn: "FollowUpPlanId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FollowUpResponses_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "FollowUpAnswers",
                columns: table => new
                {
                    FollowUpAnswerId = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FollowUpResponseId = table.Column<long>(type: "bigint", nullable: false),
                    FollowUpQuestionId = table.Column<int>(type: "int", nullable: false),
                    QuestionCode = table.Column<string>(type: "nvarchar(64)", maxLength: 64, nullable: false),
                    Answer = table.Column<int>(type: "int", nullable: false),
                    Points = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FollowUpAnswers", x => x.FollowUpAnswerId);
                    table.ForeignKey(
                        name: "FK_FollowUpAnswers_FollowUpQuestions_FollowUpQuestionId",
                        column: x => x.FollowUpQuestionId,
                        principalTable: "FollowUpQuestions",
                        principalColumn: "FollowUpQuestionId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FollowUpAnswers_FollowUpResponses_FollowUpResponseId",
                        column: x => x.FollowUpResponseId,
                        principalTable: "FollowUpResponses",
                        principalColumn: "FollowUpResponseId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "RiskAlerts",
                columns: table => new
                {
                    RiskAlertId = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    DoctorId = table.Column<int>(type: "int", nullable: true),
                    Type = table.Column<int>(type: "int", nullable: false),
                    Severity = table.Column<int>(type: "int", nullable: false),
                    RiskLevel = table.Column<int>(type: "int", nullable: false),
                    Message = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    FollowUpResponseId = table.Column<long>(type: "bigint", nullable: true),
                    RaisedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Acknowledged = table.Column<bool>(type: "bit", nullable: false),
                    AcknowledgedAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    AcknowledgedByUserId = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Resolved = table.Column<bool>(type: "bit", nullable: false),
                    ResolvedAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    ResolutionNotes = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RiskAlerts", x => x.RiskAlertId);
                    table.ForeignKey(
                        name: "FK_RiskAlerts_Doctors_DoctorId",
                        column: x => x.DoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_RiskAlerts_FollowUpResponses_FollowUpResponseId",
                        column: x => x.FollowUpResponseId,
                        principalTable: "FollowUpResponses",
                        principalColumn: "FollowUpResponseId",
                        onDelete: ReferentialAction.SetNull);
                    table.ForeignKey(
                        name: "FK_RiskAlerts_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpAnswers_FollowUpQuestionId",
                table: "FollowUpAnswers",
                column: "FollowUpQuestionId");

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpAnswers_FollowUpResponseId",
                table: "FollowUpAnswers",
                column: "FollowUpResponseId");

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpPlans_DoctorId",
                table: "FollowUpPlans",
                column: "DoctorId");

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpPlans_PatientId_Status",
                table: "FollowUpPlans",
                columns: new[] { "PatientId", "Status" });

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpPlans_Status_NextPromptAt",
                table: "FollowUpPlans",
                columns: new[] { "Status", "NextPromptAt" });

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpQuestions_FollowUpPlanId",
                table: "FollowUpQuestions",
                column: "FollowUpPlanId");

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpResponses_FollowUpPlanId",
                table: "FollowUpResponses",
                column: "FollowUpPlanId");

            migrationBuilder.CreateIndex(
                name: "IX_FollowUpResponses_PatientId_CreatedAt",
                table: "FollowUpResponses",
                columns: new[] { "PatientId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_MedicationLogs_MedicationDoseId",
                table: "MedicationLogs",
                column: "MedicationDoseId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_MedicationLogs_MedicationScheduleId",
                table: "MedicationLogs",
                column: "MedicationScheduleId");

            migrationBuilder.CreateIndex(
                name: "IX_MedicationLogs_PatientId_Status",
                table: "MedicationLogs",
                columns: new[] { "PatientId", "Status" });

            migrationBuilder.CreateIndex(
                name: "IX_PatientQrCodes_PatientId_Revoked_CreatedAt",
                table: "PatientQrCodes",
                columns: new[] { "PatientId", "Revoked", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_RiskAlerts_DoctorId_Resolved_RaisedAt",
                table: "RiskAlerts",
                columns: new[] { "DoctorId", "Resolved", "RaisedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_RiskAlerts_FollowUpResponseId",
                table: "RiskAlerts",
                column: "FollowUpResponseId");

            migrationBuilder.CreateIndex(
                name: "IX_RiskAlerts_PatientId_Resolved_RaisedAt",
                table: "RiskAlerts",
                columns: new[] { "PatientId", "Resolved", "RaisedAt" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(name: "FollowUpAnswers");
            migrationBuilder.DropTable(name: "MedicationLogs");
            migrationBuilder.DropTable(name: "PatientQrCodes");
            migrationBuilder.DropTable(name: "RiskAlerts");
            migrationBuilder.DropTable(name: "FollowUpQuestions");
            migrationBuilder.DropTable(name: "FollowUpResponses");
            migrationBuilder.DropTable(name: "FollowUpPlans");
        }
    }
}
