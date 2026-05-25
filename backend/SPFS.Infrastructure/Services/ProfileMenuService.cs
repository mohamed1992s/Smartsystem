using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Profile;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class ProfileMenuService : IProfileMenuService
{
    private readonly AppDbContext _db;

    public ProfileMenuService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<ProfileDto> GetProfileAsync(string userId)
    {
        var user = await _db.Users
            .AsNoTracking()
            .Include(u => u.Patient)
            .Include(u => u.Doctor)
            .FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new NotFoundException("User not found.");

        return await MapProfileAsync(user);
    }

    public async Task<ProfileDto> UpdateProfileAsync(string userId, UpdateProfileRequest request)
    {
        var user = await _db.Users
            .Include(u => u.Patient)
            .Include(u => u.Doctor)
            .FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new NotFoundException("User not found.");

        if (!string.IsNullOrWhiteSpace(request.Name))
        {
            user.FullName = request.Name.Trim();
        }

        if (request.Phone is not null)
        {
            var phone = request.Phone.Trim();
            user.PhoneNumber = phone;

            if (user.Patient is not null)
            {
                user.Patient.PhoneNumber = phone;
            }

            if (user.Doctor is not null)
            {
                user.Doctor.PhoneNumber = phone;
            }
        }

        await _db.SaveChangesAsync();
        return await MapProfileAsync(user);
    }

    public async Task<AvatarUploadDto> UpdateAvatarAsync(string userId, string avatarUrl)
    {
        var user = await _db.Users.FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new NotFoundException("User not found.");

        user.AvatarUrl = avatarUrl;
        await _db.SaveChangesAsync();

        return new AvatarUploadDto
        {
            AvatarUrl = avatarUrl,
            Avatar = avatarUrl
        };
    }

    public async Task<IReadOnlyList<PaymentMethodDto>> GetPaymentMethodsAsync(string userId)
    {
        return await _db.PaymentMethods
            .AsNoTracking()
            .Where(p => p.UserId == userId)
            .OrderByDescending(p => p.IsDefault)
            .ThenByDescending(p => p.CreatedAt)
            .Select(p => new PaymentMethodDto
            {
                Id = p.Id,
                CardHolderName = p.CardHolderName,
                CardBrand = p.CardBrand,
                Last4 = p.Last4,
                ExpiryMonth = p.ExpiryMonth,
                ExpiryYear = p.ExpiryYear,
                IsDefault = p.IsDefault,
                CreatedAt = p.CreatedAt
            })
            .ToListAsync();
    }

    public async Task<PaymentMethodDto> AddPaymentMethodAsync(
        string userId,
        CreatePaymentMethodRequest request)
    {
        await EnsureUserExistsAsync(userId);

        var hasAny = await _db.PaymentMethods.AnyAsync(p => p.UserId == userId);
        var makeDefault = request.IsDefault || !hasAny;

        if (makeDefault)
        {
            await _db.PaymentMethods
                .Where(p => p.UserId == userId && p.IsDefault)
                .ExecuteUpdateAsync(s => s.SetProperty(p => p.IsDefault, false));
        }

        var paymentMethod = new PaymentMethod
        {
            UserId = userId,
            CardHolderName = request.CardHolderName.Trim(),
            CardBrand = request.CardBrand.Trim(),
            Last4 = request.Last4.Trim(),
            ExpiryMonth = request.ExpiryMonth,
            ExpiryYear = request.ExpiryYear,
            IsDefault = makeDefault,
            CreatedAt = DateTime.UtcNow
        };

        _db.PaymentMethods.Add(paymentMethod);
        await _db.SaveChangesAsync();

        return MapPaymentMethod(paymentMethod);
    }

    public async Task DeletePaymentMethodAsync(string userId, int id)
    {
        var paymentMethod = await _db.PaymentMethods
            .FirstOrDefaultAsync(p => p.Id == id && p.UserId == userId)
            ?? throw new NotFoundException("Payment method not found.");

        var wasDefault = paymentMethod.IsDefault;
        _db.PaymentMethods.Remove(paymentMethod);
        await _db.SaveChangesAsync();

        if (wasDefault)
        {
            var next = await _db.PaymentMethods
                .Where(p => p.UserId == userId)
                .OrderByDescending(p => p.CreatedAt)
                .FirstOrDefaultAsync();

            if (next is not null)
            {
                next.IsDefault = true;
                await _db.SaveChangesAsync();
            }
        }
    }

    public async Task SetDefaultPaymentMethodAsync(string userId, int id)
    {
        var target = await _db.PaymentMethods
            .FirstOrDefaultAsync(p => p.Id == id && p.UserId == userId)
            ?? throw new NotFoundException("Payment method not found.");

        await _db.PaymentMethods
            .Where(p => p.UserId == userId && p.IsDefault)
            .ExecuteUpdateAsync(s => s.SetProperty(p => p.IsDefault, false));

        target.IsDefault = true;
        await _db.SaveChangesAsync();
    }

    public async Task<IReadOnlyList<SupportTicketDto>> GetSupportTicketsAsync(string userId)
    {
        return await _db.SupportTickets
            .AsNoTracking()
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.CreatedAt)
            .Select(t => new SupportTicketDto
            {
                Id = t.Id,
                Subject = t.Subject,
                Message = t.Message,
                Status = t.Status,
                CreatedAt = t.CreatedAt,
                UpdatedAt = t.UpdatedAt
            })
            .ToListAsync();
    }

    public async Task<SupportTicketDto> CreateSupportTicketAsync(
        string userId,
        CreateSupportTicketRequest request)
    {
        await EnsureUserExistsAsync(userId);

        var now = DateTime.UtcNow;
        var ticket = new SupportTicket
        {
            UserId = userId,
            Subject = request.Subject.Trim(),
            Message = request.Message.Trim(),
            CreatedAt = now,
            UpdatedAt = now
        };

        _db.SupportTickets.Add(ticket);
        await _db.SaveChangesAsync();

        return MapSupportTicket(ticket);
    }

    private async Task<ProfileDto> MapProfileAsync(ApplicationUser user)
    {
        var role = await GetRoleAsync(user.Id);
        var patient = user.Patient;
        var doctor = user.Doctor;

        return new ProfileDto
        {
            Id = user.Id,
            Name = user.FullName,
            Email = user.Email ?? string.Empty,
            Phone = patient?.PhoneNumber ?? doctor?.PhoneNumber ?? user.PhoneNumber ?? string.Empty,
            Role = role,
            Avatar = user.AvatarUrl,
            AvatarUrl = user.AvatarUrl,
            Specialty = doctor?.Specialization,
            Gender = patient?.Gender.ToString(),
            Age = patient?.DateOfBirth is DateTime dob ? CalculateAge(dob) : null,
            Address = null
        };
    }

    private async Task<string> GetRoleAsync(string userId)
    {
        return await (
            from userRole in _db.UserRoles
            join role in _db.Roles on userRole.RoleId equals role.Id
            where userRole.UserId == userId
            select role.Name
        ).FirstOrDefaultAsync() ?? string.Empty;
    }

    private async Task EnsureUserExistsAsync(string userId)
    {
        var exists = await _db.Users.AnyAsync(u => u.Id == userId);
        if (!exists)
        {
            throw new NotFoundException("User not found.");
        }
    }

    private static int CalculateAge(DateTime dateOfBirth)
    {
        var today = DateTime.UtcNow.Date;
        var age = today.Year - dateOfBirth.Date.Year;
        if (dateOfBirth.Date > today.AddYears(-age))
        {
            age--;
        }

        return Math.Max(age, 0);
    }

    private static PaymentMethodDto MapPaymentMethod(PaymentMethod p) => new()
    {
        Id = p.Id,
        CardHolderName = p.CardHolderName,
        CardBrand = p.CardBrand,
        Last4 = p.Last4,
        ExpiryMonth = p.ExpiryMonth,
        ExpiryYear = p.ExpiryYear,
        IsDefault = p.IsDefault,
        CreatedAt = p.CreatedAt
    };

    private static SupportTicketDto MapSupportTicket(SupportTicket t) => new()
    {
        Id = t.Id,
        Subject = t.Subject,
        Message = t.Message,
        Status = t.Status,
        CreatedAt = t.CreatedAt,
        UpdatedAt = t.UpdatedAt
    };
}
