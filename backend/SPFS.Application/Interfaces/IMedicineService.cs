using SPFS.Application.DTOs.Pharmacy;

namespace SPFS.Application.Interfaces;

public interface IMedicineService
{
    Task<IReadOnlyList<MedicineCategoryDto>> GetCategoriesAsync(bool activeOnly = true);
    Task<MedicineCategoryDto> GetCategoryByIdAsync(int id, bool activeOnly = true);
    Task<MedicineCategoryDto> CreateCategoryAsync(CreateMedicineCategoryRequest request);
    Task<MedicineCategoryDto> UpdateCategoryAsync(int id, UpdateMedicineCategoryRequest request);
    Task DeactivateCategoryAsync(int id);

    Task<IReadOnlyList<MedicineDto>> GetAllMedicinesAsync(bool activeOnly = true);
    Task<MedicineDto> GetMedicineByIdAsync(int id, bool activeOnly = true);
    Task<IReadOnlyList<MedicineDto>> SearchMedicinesAsync(string query, bool activeOnly = true);
    Task<IReadOnlyList<MedicineDto>> GetMedicinesByCategoryAsync(int categoryId, bool activeOnly = true);
    Task<MedicineDto> CreateMedicineAsync(CreateMedicineRequest request);
    Task<MedicineDto> UpdateMedicineAsync(int id, UpdateMedicineRequest request);
    Task DeactivateMedicineAsync(int id);
    Task<MedicineDto> UpdateStockAsync(int id, int newStockQuantity, string reason, string createdByUserId);
    Task<IReadOnlyList<MedicineDto>> GetLowStockMedicinesAsync();
}
