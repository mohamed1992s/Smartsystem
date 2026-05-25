using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Admin;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class AdminService : IAdminService
{
    private readonly UserManager<ApplicationUser> _userManager;
    private readonly AppDbContext _db;

    public AdminService(UserManager<ApplicationUser> userManager, AppDbContext db)
    {
        _userManager = userManager;
        _db = db;
    }

    public async Task<int> CreateDoctorAsync(CreateDoctorDto dto)
    {
        var user = await CreateIdentityUserAsync(dto.FullName, dto.Email, dto.Password, RoleNames.Doctor);

        var doctor = new Doctor
        {
            UserId = user.Id,
            Specialization = dto.Specialization,
            PhoneNumber = dto.PhoneNumber
        };
        _db.Doctors.Add(doctor);
        await _db.SaveChangesAsync();
        return doctor.DoctorId;
    }

    public async Task<int> CreatePatientAsync(CreatePatientDto dto)
    {
        var doctorExists = await _db.Doctors.AnyAsync(d => d.DoctorId == dto.AssignedDoctorId);
        if (!doctorExists)
            throw new NotFoundException($"Doctor #{dto.AssignedDoctorId} does not exist.");

        var user = await CreateIdentityUserAsync(dto.FullName, dto.Email, dto.Password, RoleNames.Patient);

        var patient = new Patient
        {
            UserId = user.Id,
            DoctorId = dto.AssignedDoctorId,
            DateOfBirth = dto.DateOfBirth,
            Gender = dto.Gender,
            PhoneNumber = dto.PhoneNumber,
            Diagnosis = dto.Diagnosis,
            DischargeDate = dto.DischargeDate
        };
        _db.Patients.Add(patient);
        await _db.SaveChangesAsync();
        return patient.PatientId;
    }

    public async Task<int> CreateFamilyMemberAsync(CreateFamilyMemberDto dto)
    {
        var patientExists = await _db.Patients.AnyAsync(p => p.PatientId == dto.LinkedPatientId);
        if (!patientExists)
            throw new NotFoundException($"Patient #{dto.LinkedPatientId} does not exist.");

        var user = await CreateIdentityUserAsync(dto.FullName, dto.Email, dto.Password, RoleNames.Family);

        var family = new FamilyMember
        {
            UserId = user.Id,
            PatientId = dto.LinkedPatientId,
            PhoneNumber = dto.PhoneNumber,
            Relationship = dto.Relationship
        };
        _db.FamilyMembers.Add(family);
        await _db.SaveChangesAsync();
        return family.FamilyMemberId;
    }

    private async Task<ApplicationUser> CreateIdentityUserAsync(
        string fullName, string email, string password, string role)
    {
        var existing = await _userManager.FindByEmailAsync(email);
        if (existing != null)
            throw new AppException($"A user with email '{email}' already exists.");

        var user = new ApplicationUser
        {
            UserName = email,
            Email = email,
            FullName = fullName,
            EmailConfirmed = true,
            IsActive = true
        };

        var createResult = await _userManager.CreateAsync(user, password);
        if (!createResult.Succeeded)
            throw new AppException(string.Join("; ", createResult.Errors.Select(e => e.Description)));

        var roleResult = await _userManager.AddToRoleAsync(user, role);
        if (!roleResult.Succeeded)
        {
            // Roll back the partially created user to keep things consistent.
            await _userManager.DeleteAsync(user);
            throw new AppException(string.Join("; ", roleResult.Errors.Select(e => e.Description)));
        }

        return user;
    }
}
