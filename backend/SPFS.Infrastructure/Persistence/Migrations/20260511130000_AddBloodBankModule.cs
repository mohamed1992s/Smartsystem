using System;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using SPFS.Infrastructure.Persistence;

#nullable disable

namespace SPFS.Infrastructure.Persistence.Migrations
{
    [DbContext(typeof(AppDbContext))]
    [Migration("20260511130000_AddBloodBankModule")]
    public partial class AddBloodBankModule : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "BloodDonations",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    DonorName = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    DonorPhone = table.Column<string>(type: "nvarchar(30)", maxLength: 30, nullable: true),
                    DonorBloodType = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    UnitsDonated = table.Column<int>(type: "int", nullable: false),
                    DonationDate = table.Column<DateTime>(type: "datetime2", nullable: false),
                    Notes = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    CreatedByUserId = table.Column<string>(type: "nvarchar(450)", maxLength: 450, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BloodDonations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_BloodDonations_AspNetUsers_CreatedByUserId",
                        column: x => x.CreatedByUserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "BloodInventories",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    BloodType = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    AvailableUnits = table.Column<int>(type: "int", nullable: false),
                    ReservedUnits = table.Column<int>(type: "int", nullable: false),
                    MinimumRequiredUnits = table.Column<int>(type: "int", nullable: false),
                    LastUpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedByUserId = table.Column<string>(type: "nvarchar(450)", maxLength: 450, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BloodInventories", x => x.Id);
                    table.ForeignKey(
                        name: "FK_BloodInventories_AspNetUsers_UpdatedByUserId",
                        column: x => x.UpdatedByUserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "BloodRequests",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    PatientId = table.Column<int>(type: "int", nullable: false),
                    DoctorId = table.Column<int>(type: "int", nullable: true),
                    RequestedBloodType = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    UnitsRequested = table.Column<int>(type: "int", nullable: false),
                    Reason = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    Urgency = table.Column<int>(type: "int", nullable: false),
                    Status = table.Column<int>(type: "int", nullable: false),
                    RejectionReason = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "datetime2", nullable: true),
                    ReviewedByUserId = table.Column<string>(type: "nvarchar(450)", maxLength: 450, nullable: true),
                    FulfilledAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BloodRequests", x => x.Id);
                    table.ForeignKey(
                        name: "FK_BloodRequests_AspNetUsers_ReviewedByUserId",
                        column: x => x.ReviewedByUserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_BloodRequests_Doctors_DoctorId",
                        column: x => x.DoctorId,
                        principalTable: "Doctors",
                        principalColumn: "DoctorId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_BloodRequests_Patients_PatientId",
                        column: x => x.PatientId,
                        principalTable: "Patients",
                        principalColumn: "PatientId",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "BloodInventoryLogs",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    BloodInventoryId = table.Column<int>(type: "int", nullable: false),
                    BloodType = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    ChangeType = table.Column<int>(type: "int", nullable: false),
                    UnitsChanged = table.Column<int>(type: "int", nullable: false),
                    OldAvailableUnits = table.Column<int>(type: "int", nullable: false),
                    NewAvailableUnits = table.Column<int>(type: "int", nullable: false),
                    Reason = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    CreatedByUserId = table.Column<string>(type: "nvarchar(450)", maxLength: 450, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BloodInventoryLogs", x => x.Id);
                    table.ForeignKey(
                        name: "FK_BloodInventoryLogs_AspNetUsers_CreatedByUserId",
                        column: x => x.CreatedByUserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_BloodInventoryLogs_BloodInventories_BloodInventoryId",
                        column: x => x.BloodInventoryId,
                        principalTable: "BloodInventories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_BloodDonations_CreatedByUserId",
                table: "BloodDonations",
                column: "CreatedByUserId");

            migrationBuilder.CreateIndex(
                name: "IX_BloodDonations_DonorBloodType_DonationDate",
                table: "BloodDonations",
                columns: new[] { "DonorBloodType", "DonationDate" });

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventories_AvailableUnits",
                table: "BloodInventories",
                column: "AvailableUnits");

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventories_BloodType",
                table: "BloodInventories",
                column: "BloodType",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventories_UpdatedByUserId",
                table: "BloodInventories",
                column: "UpdatedByUserId");

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventoryLogs_BloodInventoryId_CreatedAt",
                table: "BloodInventoryLogs",
                columns: new[] { "BloodInventoryId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventoryLogs_BloodType",
                table: "BloodInventoryLogs",
                column: "BloodType");

            migrationBuilder.CreateIndex(
                name: "IX_BloodInventoryLogs_CreatedByUserId",
                table: "BloodInventoryLogs",
                column: "CreatedByUserId");

            migrationBuilder.CreateIndex(
                name: "IX_BloodRequests_DoctorId_CreatedAt",
                table: "BloodRequests",
                columns: new[] { "DoctorId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_BloodRequests_PatientId_CreatedAt",
                table: "BloodRequests",
                columns: new[] { "PatientId", "CreatedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_BloodRequests_RequestedBloodType",
                table: "BloodRequests",
                column: "RequestedBloodType");

            migrationBuilder.CreateIndex(
                name: "IX_BloodRequests_ReviewedByUserId",
                table: "BloodRequests",
                column: "ReviewedByUserId");

            migrationBuilder.CreateIndex(
                name: "IX_BloodRequests_Status_Urgency_CreatedAt",
                table: "BloodRequests",
                columns: new[] { "Status", "Urgency", "CreatedAt" });
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(name: "BloodDonations");
            migrationBuilder.DropTable(name: "BloodInventoryLogs");
            migrationBuilder.DropTable(name: "BloodRequests");
            migrationBuilder.DropTable(name: "BloodInventories");
        }
    }
}
