using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.Pharmacy;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class MedicineService : IMedicineService
{
    private const int LowStockThreshold = 10;
    private readonly AppDbContext _db;

    public MedicineService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<IReadOnlyList<MedicineCategoryDto>> GetCategoriesAsync(bool activeOnly = true)
    {
        var query = _db.MedicineCategories.AsNoTracking();
        if (activeOnly) query = query.Where(c => c.IsActive);

        return await query
            .OrderBy(c => c.NameEn)
            .Select(c => MapCategory(c))
            .ToListAsync();
    }

    public async Task<MedicineCategoryDto> GetCategoryByIdAsync(int id, bool activeOnly = true)
    {
        var category = await CategoryQuery(activeOnly)
            .FirstOrDefaultAsync(c => c.Id == id)
            ?? throw new NotFoundException($"Medicine category #{id} not found.");

        return MapCategory(category);
    }

    public async Task<MedicineCategoryDto> CreateCategoryAsync(CreateMedicineCategoryRequest request)
    {
        var category = new MedicineCategory
        {
            NameEn = request.NameEn.Trim(),
            NameAr = request.NameAr.Trim(),
            DescriptionEn = request.DescriptionEn.Trim(),
            DescriptionAr = request.DescriptionAr.Trim(),
            IsActive = request.IsActive,
            CreatedAt = DateTime.UtcNow
        };

        _db.MedicineCategories.Add(category);
        await _db.SaveChangesAsync();
        return MapCategory(category);
    }

    public async Task<MedicineCategoryDto> UpdateCategoryAsync(int id, UpdateMedicineCategoryRequest request)
    {
        var category = await _db.MedicineCategories.FirstOrDefaultAsync(c => c.Id == id)
            ?? throw new NotFoundException($"Medicine category #{id} not found.");

        category.NameEn = request.NameEn.Trim();
        category.NameAr = request.NameAr.Trim();
        category.DescriptionEn = request.DescriptionEn.Trim();
        category.DescriptionAr = request.DescriptionAr.Trim();
        category.IsActive = request.IsActive;
        category.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync();
        return MapCategory(category);
    }

    public async Task DeactivateCategoryAsync(int id)
    {
        var category = await _db.MedicineCategories.FirstOrDefaultAsync(c => c.Id == id)
            ?? throw new NotFoundException($"Medicine category #{id} not found.");

        category.IsActive = false;
        category.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();
    }

    public async Task<IReadOnlyList<MedicineDto>> GetAllMedicinesAsync(bool activeOnly = true)
    {
        return await MedicineQuery(activeOnly)
            .OrderBy(m => m.NameEn)
            .Select(m => MapMedicine(m))
            .ToListAsync();
    }

    public async Task<MedicineDto> GetMedicineByIdAsync(int id, bool activeOnly = true)
    {
        var medicine = await MedicineQuery(activeOnly)
            .FirstOrDefaultAsync(m => m.Id == id)
            ?? throw new NotFoundException($"Medicine #{id} not found.");

        return MapMedicine(medicine);
    }

    public async Task<IReadOnlyList<MedicineDto>> SearchMedicinesAsync(string query, bool activeOnly = true)
    {
        query = query.Trim();
        if (string.IsNullOrWhiteSpace(query))
            return await GetAllMedicinesAsync(activeOnly);

        var like = $"%{query}%";
        return await MedicineQuery(activeOnly)
            .Where(m => EF.Functions.Like(m.NameEn, like)
                        || EF.Functions.Like(m.NameAr, like)
                        || EF.Functions.Like(m.Manufacturer, like))
            .OrderBy(m => m.NameEn)
            .Select(m => MapMedicine(m))
            .ToListAsync();
    }

    public async Task<IReadOnlyList<MedicineDto>> GetMedicinesByCategoryAsync(
        int categoryId,
        bool activeOnly = true)
    {
        return await MedicineQuery(activeOnly)
            .Where(m => m.CategoryId == categoryId)
            .OrderBy(m => m.NameEn)
            .Select(m => MapMedicine(m))
            .ToListAsync();
    }

    public async Task<MedicineDto> CreateMedicineAsync(CreateMedicineRequest request)
    {
        await EnsureActiveCategoryAsync(request.CategoryId);

        var medicine = new Medicine
        {
            NameEn = request.NameEn.Trim(),
            NameAr = request.NameAr.Trim(),
            DescriptionEn = request.DescriptionEn.Trim(),
            DescriptionAr = request.DescriptionAr.Trim(),
            CategoryId = request.CategoryId,
            DosageForm = request.DosageForm.Trim(),
            Strength = request.Strength.Trim(),
            Manufacturer = request.Manufacturer.Trim(),
            Price = request.Price,
            StockQuantity = request.StockQuantity,
            RequiresPrescription = request.RequiresPrescription,
            IsActive = request.IsActive,
            CreatedAt = DateTime.UtcNow
        };

        _db.Medicines.Add(medicine);
        await _db.SaveChangesAsync();
        return await GetMedicineByIdAsync(medicine.Id, activeOnly: false);
    }

    public async Task<MedicineDto> UpdateMedicineAsync(int id, UpdateMedicineRequest request)
    {
        await EnsureActiveCategoryAsync(request.CategoryId);

        var medicine = await _db.Medicines.FirstOrDefaultAsync(m => m.Id == id)
            ?? throw new NotFoundException($"Medicine #{id} not found.");

        medicine.NameEn = request.NameEn.Trim();
        medicine.NameAr = request.NameAr.Trim();
        medicine.DescriptionEn = request.DescriptionEn.Trim();
        medicine.DescriptionAr = request.DescriptionAr.Trim();
        medicine.CategoryId = request.CategoryId;
        medicine.DosageForm = request.DosageForm.Trim();
        medicine.Strength = request.Strength.Trim();
        medicine.Manufacturer = request.Manufacturer.Trim();
        medicine.Price = request.Price;
        medicine.StockQuantity = request.StockQuantity;
        medicine.RequiresPrescription = request.RequiresPrescription;
        medicine.IsActive = request.IsActive;
        medicine.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync();
        return await GetMedicineByIdAsync(medicine.Id, activeOnly: false);
    }

    public async Task DeactivateMedicineAsync(int id)
    {
        var medicine = await _db.Medicines.FirstOrDefaultAsync(m => m.Id == id)
            ?? throw new NotFoundException($"Medicine #{id} not found.");

        medicine.IsActive = false;
        medicine.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();
    }

    public async Task<MedicineDto> UpdateStockAsync(
        int id,
        int newStockQuantity,
        string reason,
        string createdByUserId)
    {
        if (newStockQuantity < 0)
            throw new AppException("Stock quantity cannot be negative.");

        var medicine = await _db.Medicines.FirstOrDefaultAsync(m => m.Id == id)
            ?? throw new NotFoundException($"Medicine #{id} not found.");

        var oldQuantity = medicine.StockQuantity;
        medicine.StockQuantity = newStockQuantity;
        medicine.UpdatedAt = DateTime.UtcNow;

        _db.MedicineStockLogs.Add(new MedicineStockLog
        {
            MedicineId = medicine.Id,
            ChangeType = MedicineStockChangeType.ManualAdjustment,
            QuantityChanged = newStockQuantity - oldQuantity,
            OldQuantity = oldQuantity,
            NewQuantity = newStockQuantity,
            Reason = string.IsNullOrWhiteSpace(reason) ? "Manual stock update." : reason.Trim(),
            CreatedAt = DateTime.UtcNow,
            CreatedByUserId = createdByUserId
        });

        await _db.SaveChangesAsync();
        return await GetMedicineByIdAsync(medicine.Id, activeOnly: false);
    }

    public async Task<IReadOnlyList<MedicineDto>> GetLowStockMedicinesAsync()
    {
        return await MedicineQuery(activeOnly: false)
            .Where(m => m.IsActive && m.StockQuantity <= LowStockThreshold)
            .OrderBy(m => m.StockQuantity)
            .ThenBy(m => m.NameEn)
            .Select(m => MapMedicine(m))
            .ToListAsync();
    }

    private IQueryable<MedicineCategory> CategoryQuery(bool activeOnly)
    {
        var query = _db.MedicineCategories.AsNoTracking();
        return activeOnly ? query.Where(c => c.IsActive) : query;
    }

    private IQueryable<Medicine> MedicineQuery(bool activeOnly)
    {
        var query = _db.Medicines.AsNoTracking().Include(m => m.Category);
        return activeOnly
            ? query.Where(m => m.IsActive && m.Category.IsActive)
            : query;
    }

    private async Task EnsureActiveCategoryAsync(int categoryId)
    {
        var exists = await _db.MedicineCategories
            .AnyAsync(c => c.Id == categoryId && c.IsActive);

        if (!exists)
            throw new NotFoundException($"Active medicine category #{categoryId} not found.");
    }

    private static MedicineCategoryDto MapCategory(MedicineCategory c) => new()
    {
        Id = c.Id,
        NameEn = c.NameEn,
        NameAr = c.NameAr,
        DescriptionEn = c.DescriptionEn,
        DescriptionAr = c.DescriptionAr,
        IsActive = c.IsActive
    };

    private static MedicineDto MapMedicine(Medicine m) => new()
    {
        Id = m.Id,
        NameEn = m.NameEn,
        NameAr = m.NameAr,
        DescriptionEn = m.DescriptionEn,
        DescriptionAr = m.DescriptionAr,
        CategoryId = m.CategoryId,
        CategoryNameEn = m.Category.NameEn,
        CategoryNameAr = m.Category.NameAr,
        DosageForm = m.DosageForm,
        Strength = m.Strength,
        Manufacturer = m.Manufacturer,
        Price = m.Price,
        StockQuantity = m.StockQuantity,
        RequiresPrescription = m.RequiresPrescription,
        IsActive = m.IsActive
    };
}
