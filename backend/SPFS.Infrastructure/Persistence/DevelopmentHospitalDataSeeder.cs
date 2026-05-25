using Microsoft.EntityFrameworkCore;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;

namespace SPFS.Infrastructure.Persistence;

public static class DevelopmentHospitalDataSeeder
{
    private static readonly MedicineCategorySeed[] MedicineCategories =
    {
        new("Pain Relief", "Pain Relief", "Pain relief medicines for common aches and inflammation.", "Pain relief medicines for common aches and inflammation."),
        new("Antibiotics", "Antibiotics", "Prescription antibacterial medicines for common infections.", "Prescription antibacterial medicines for common infections."),
        new("Antipyretics", "Antipyretics", "Medicines used to reduce fever.", "Medicines used to reduce fever."),
        new("Allergy", "Allergy", "Antihistamines and allergy symptom relief medicines.", "Antihistamines and allergy symptom relief medicines."),
        new("Gastrointestinal", "Gastrointestinal", "Digestive health, reflux, nausea, diarrhea, and hydration medicines.", "Digestive health, reflux, nausea, diarrhea, and hydration medicines."),
        new("Diabetes", "Diabetes", "Diabetes management medicines and supplies.", "Diabetes management medicines and supplies."),
        new("Hypertension", "Hypertension", "Blood pressure and cardiovascular medicines.", "Blood pressure and cardiovascular medicines."),
        new("Vitamins & Supplements", "Vitamins & Supplements", "Daily vitamins, minerals, and nutritional supplements.", "Daily vitamins, minerals, and nutritional supplements."),
        new("Respiratory", "Respiratory", "Respiratory medicines for cough, wheezing, and airway inflammation.", "Respiratory medicines for cough, wheezing, and airway inflammation."),
        new("Dermatology", "Dermatology", "Skin creams and topical treatments.", "Skin creams and topical treatments."),
        new("Eye & Ear", "Eye & Ear", "Eye drops and ear care preparations.", "Eye drops and ear care preparations."),
        new("Pediatric", "Pediatric", "Child-friendly medicines and supportive care items.", "Child-friendly medicines and supportive care items.")
    };

    private static readonly MedicineSeed[] Medicines =
    {
        new("Paracetamol 500mg tablets", "Paracetamol 500mg tablets", "Pain and fever relief tablets.", "Pain and fever relief tablets.", "Antipyretics", "Tablet", "500mg", "Napd Hospital Pharmacy", 18m, 180, false),
        new("Ibuprofen 400mg tablets", "Ibuprofen 400mg tablets", "Non-steroidal anti-inflammatory pain relief.", "Non-steroidal anti-inflammatory pain relief.", "Pain Relief", "Tablet", "400mg", "Napd Hospital Pharmacy", 32m, 120, false),
        new("Diclofenac 50mg tablets", "Diclofenac 50mg tablets", "Anti-inflammatory pain relief tablets.", "Anti-inflammatory pain relief tablets.", "Pain Relief", "Tablet", "50mg", "Napd Hospital Pharmacy", 38m, 80, true),
        new("Ketoprofen gel", "Ketoprofen gel", "Topical gel for muscle and joint pain.", "Topical gel for muscle and joint pain.", "Pain Relief", "Gel", "2.5%", "Napd Hospital Pharmacy", 65m, 45, false),
        new("Aspirin 81mg tablets", "Aspirin 81mg tablets", "Low-dose aspirin tablets for cardiovascular support.", "Low-dose aspirin tablets for cardiovascular support.", "Pain Relief", "Tablet", "81mg", "Napd Hospital Pharmacy", 28m, 110, true),

        new("Amoxicillin 500mg capsules", "Amoxicillin 500mg capsules", "Prescription antibiotic capsules.", "Prescription antibiotic capsules.", "Antibiotics", "Capsule", "500mg", "Napd Hospital Pharmacy", 55m, 60, true),
        new("Amoxicillin/Clavulanate 625mg tablets", "Amoxicillin/Clavulanate 625mg tablets", "Prescription broad-spectrum antibiotic tablets.", "Prescription broad-spectrum antibiotic tablets.", "Antibiotics", "Tablet", "625mg", "Napd Hospital Pharmacy", 135m, 40, true),
        new("Azithromycin 500mg tablets", "Azithromycin 500mg tablets", "Prescription macrolide antibiotic tablets.", "Prescription macrolide antibiotic tablets.", "Antibiotics", "Tablet", "500mg", "Napd Hospital Pharmacy", 95m, 35, true),
        new("Cefixime 400mg capsules", "Cefixime 400mg capsules", "Prescription cephalosporin antibiotic capsules.", "Prescription cephalosporin antibiotic capsules.", "Antibiotics", "Capsule", "400mg", "Napd Hospital Pharmacy", 120m, 30, true),
        new("Metronidazole 500mg tablets", "Metronidazole 500mg tablets", "Prescription antimicrobial tablets.", "Prescription antimicrobial tablets.", "Antibiotics", "Tablet", "500mg", "Napd Hospital Pharmacy", 42m, 70, true),
        new("Ciprofloxacin 500mg tablets", "Ciprofloxacin 500mg tablets", "Prescription fluoroquinolone antibiotic tablets.", "Prescription fluoroquinolone antibiotic tablets.", "Antibiotics", "Tablet", "500mg", "Napd Hospital Pharmacy", 58m, 50, true),

        new("Cetirizine 10mg tablets", "Cetirizine 10mg tablets", "Non-drowsy allergy relief tablets.", "Non-drowsy allergy relief tablets.", "Allergy", "Tablet", "10mg", "Napd Hospital Pharmacy", 24m, 150, false),
        new("Loratadine 10mg tablets", "Loratadine 10mg tablets", "Antihistamine tablets for allergy symptoms.", "Antihistamine tablets for allergy symptoms.", "Allergy", "Tablet", "10mg", "Napd Hospital Pharmacy", 26m, 130, false),
        new("Fexofenadine 120mg tablets", "Fexofenadine 120mg tablets", "Antihistamine tablets for seasonal allergy symptoms.", "Antihistamine tablets for seasonal allergy symptoms.", "Allergy", "Tablet", "120mg", "Napd Hospital Pharmacy", 45m, 90, false),
        new("Chlorpheniramine tablets", "Chlorpheniramine tablets", "Antihistamine tablets for allergy and cold symptoms.", "Antihistamine tablets for allergy and cold symptoms.", "Allergy", "Tablet", "4mg", "Napd Hospital Pharmacy", 12m, 160, false),

        new("Omeprazole 20mg capsules", "Omeprazole 20mg capsules", "Acid reflux and heartburn relief capsules.", "Acid reflux and heartburn relief capsules.", "Gastrointestinal", "Capsule", "20mg", "Napd Hospital Pharmacy", 48m, 120, false),
        new("Pantoprazole 40mg tablets", "Pantoprazole 40mg tablets", "Proton pump inhibitor tablets for acid reflux.", "Proton pump inhibitor tablets for acid reflux.", "Gastrointestinal", "Tablet", "40mg", "Napd Hospital Pharmacy", 62m, 100, false),
        new("Antacid suspension", "Antacid suspension", "Oral suspension for heartburn and indigestion.", "Oral suspension for heartburn and indigestion.", "Gastrointestinal", "Suspension", "200ml", "Napd Hospital Pharmacy", 36m, 75, false),
        new("Domperidone 10mg tablets", "Domperidone 10mg tablets", "Prescription anti-nausea tablets.", "Prescription anti-nausea tablets.", "Gastrointestinal", "Tablet", "10mg", "Napd Hospital Pharmacy", 34m, 80, true),
        new("Loperamide 2mg capsules", "Loperamide 2mg capsules", "Capsules for short-term diarrhea relief.", "Capsules for short-term diarrhea relief.", "Gastrointestinal", "Capsule", "2mg", "Napd Hospital Pharmacy", 22m, 110, false),
        new("Oral Rehydration Salts sachets", "Oral Rehydration Salts sachets", "Electrolyte sachets for oral rehydration.", "Electrolyte sachets for oral rehydration.", "Gastrointestinal", "Sachet", "20.5g", "Napd Hospital Pharmacy", 10m, 200, false),

        new("Metformin 500mg tablets", "Metformin 500mg tablets", "Prescription oral diabetes medicine.", "Prescription oral diabetes medicine.", "Diabetes", "Tablet", "500mg", "Napd Hospital Pharmacy", 30m, 140, true),
        new("Metformin 1000mg tablets", "Metformin 1000mg tablets", "Prescription oral diabetes medicine.", "Prescription oral diabetes medicine.", "Diabetes", "Tablet", "1000mg", "Napd Hospital Pharmacy", 46m, 100, true),
        new("Gliclazide 30mg tablets", "Gliclazide 30mg tablets", "Prescription modified-release diabetes tablets.", "Prescription modified-release diabetes tablets.", "Diabetes", "Tablet", "30mg", "Napd Hospital Pharmacy", 72m, 70, true),
        new("Insulin pen needles", "Insulin pen needles", "Disposable needles for insulin pens.", "Disposable needles for insulin pens.", "Diabetes", "Needle", "4mm", "Napd Hospital Pharmacy", 85m, 60, false),

        new("Amlodipine 5mg tablets", "Amlodipine 5mg tablets", "Prescription calcium-channel blocker tablets.", "Prescription calcium-channel blocker tablets.", "Hypertension", "Tablet", "5mg", "Napd Hospital Pharmacy", 34m, 130, true),
        new("Amlodipine 10mg tablets", "Amlodipine 10mg tablets", "Prescription calcium-channel blocker tablets.", "Prescription calcium-channel blocker tablets.", "Hypertension", "Tablet", "10mg", "Napd Hospital Pharmacy", 48m, 90, true),
        new("Losartan 50mg tablets", "Losartan 50mg tablets", "Prescription blood pressure tablets.", "Prescription blood pressure tablets.", "Hypertension", "Tablet", "50mg", "Napd Hospital Pharmacy", 52m, 100, true),
        new("Bisoprolol 5mg tablets", "Bisoprolol 5mg tablets", "Prescription beta-blocker tablets.", "Prescription beta-blocker tablets.", "Hypertension", "Tablet", "5mg", "Napd Hospital Pharmacy", 44m, 85, true),
        new("Atorvastatin 20mg tablets", "Atorvastatin 20mg tablets", "Prescription cholesterol-lowering tablets.", "Prescription cholesterol-lowering tablets.", "Hypertension", "Tablet", "20mg", "Napd Hospital Pharmacy", 68m, 95, true),

        new("Vitamin C 1000mg tablets", "Vitamin C 1000mg tablets", "Vitamin C supplement tablets.", "Vitamin C supplement tablets.", "Vitamins & Supplements", "Tablet", "1000mg", "Napd Hospital Pharmacy", 40m, 160, false),
        new("Vitamin D3 capsules", "Vitamin D3 capsules", "Vitamin D3 supplement capsules.", "Vitamin D3 supplement capsules.", "Vitamins & Supplements", "Capsule", "1000 IU", "Napd Hospital Pharmacy", 55m, 130, false),
        new("Zinc tablets", "Zinc tablets", "Zinc supplement tablets.", "Zinc supplement tablets.", "Vitamins & Supplements", "Tablet", "50mg", "Napd Hospital Pharmacy", 35m, 150, false),
        new("Multivitamin tablets", "Multivitamin tablets", "Daily multivitamin supplement tablets.", "Daily multivitamin supplement tablets.", "Vitamins & Supplements", "Tablet", "Daily formula", "Napd Hospital Pharmacy", 75m, 120, false),
        new("Iron tablets", "Iron tablets", "Iron supplement tablets.", "Iron supplement tablets.", "Vitamins & Supplements", "Tablet", "65mg", "Napd Hospital Pharmacy", 28m, 140, false),
        new("Folic acid tablets", "Folic acid tablets", "Folic acid supplement tablets.", "Folic acid supplement tablets.", "Vitamins & Supplements", "Tablet", "5mg", "Napd Hospital Pharmacy", 18m, 160, false),

        new("Salbutamol inhaler", "Salbutamol inhaler", "Rescue inhaler for bronchospasm relief.", "Rescue inhaler for bronchospasm relief.", "Respiratory", "Inhaler", "100mcg/dose", "Napd Hospital Pharmacy", 95m, 45, true),
        new("Budesonide inhaler", "Budesonide inhaler", "Prescription inhaled corticosteroid.", "Prescription inhaled corticosteroid.", "Respiratory", "Inhaler", "200mcg/dose", "Napd Hospital Pharmacy", 180m, 30, true),
        new("Ambroxol syrup", "Ambroxol syrup", "Expectorant syrup for productive cough.", "Expectorant syrup for productive cough.", "Respiratory", "Syrup", "15mg/5ml", "Napd Hospital Pharmacy", 38m, 65, false),
        new("Dextromethorphan syrup", "Dextromethorphan syrup", "Cough suppressant syrup.", "Cough suppressant syrup.", "Respiratory", "Syrup", "15mg/5ml", "Napd Hospital Pharmacy", 42m, 60, false),

        new("Hydrocortisone cream", "Hydrocortisone cream", "Topical steroid cream for skin inflammation.", "Topical steroid cream for skin inflammation.", "Dermatology", "Cream", "1%", "Napd Hospital Pharmacy", 44m, 55, true),
        new("Clotrimazole cream", "Clotrimazole cream", "Antifungal cream for common skin infections.", "Antifungal cream for common skin infections.", "Dermatology", "Cream", "1%", "Napd Hospital Pharmacy", 36m, 55, false),
        new("Fusidic acid cream", "Fusidic acid cream", "Prescription topical antibiotic cream.", "Prescription topical antibiotic cream.", "Dermatology", "Cream", "2%", "Napd Hospital Pharmacy", 58m, 40, true),
        new("Panthenol cream", "Panthenol cream", "Soothing skin barrier support cream.", "Soothing skin barrier support cream.", "Dermatology", "Cream", "5%", "Napd Hospital Pharmacy", 48m, 60, false),

        new("Artificial tears eye drops", "Artificial tears eye drops", "Lubricating eye drops for dry eyes.", "Lubricating eye drops for dry eyes.", "Eye & Ear", "Eye drops", "10ml", "Napd Hospital Pharmacy", 52m, 70, false),
        new("Tobramycin eye drops", "Tobramycin eye drops", "Prescription antibiotic eye drops.", "Prescription antibiotic eye drops.", "Eye & Ear", "Eye drops", "0.3%", "Napd Hospital Pharmacy", 64m, 35, true),
        new("Ear wax drops", "Ear wax drops", "Ear drops to soften ear wax.", "Ear drops to soften ear wax.", "Eye & Ear", "Ear drops", "10ml", "Napd Hospital Pharmacy", 32m, 65, false),

        new("Paracetamol syrup", "Paracetamol syrup", "Child-friendly syrup for pain and fever.", "Child-friendly syrup for pain and fever.", "Pediatric", "Syrup", "120mg/5ml", "Napd Hospital Pharmacy", 24m, 100, false),
        new("Ibuprofen syrup", "Ibuprofen syrup", "Child-friendly anti-inflammatory fever relief syrup.", "Child-friendly anti-inflammatory fever relief syrup.", "Pediatric", "Syrup", "100mg/5ml", "Napd Hospital Pharmacy", 34m, 85, false),
        new("Pediatric ORS", "Pediatric ORS", "Oral rehydration sachets for children.", "Oral rehydration sachets for children.", "Pediatric", "Sachet", "Pediatric formula", "Napd Hospital Pharmacy", 9m, 180, false),
        new("Saline nasal drops", "Saline nasal drops", "Gentle saline drops for nasal congestion.", "Gentle saline drops for nasal congestion.", "Pediatric", "Nasal drops", "0.65%", "Napd Hospital Pharmacy", 18m, 120, false)
    };

    private static readonly BloodInventorySeed[] BloodInventorySeeds =
    {
        new("A+", 18, 2, 5),
        new("A-", 7, 1, 3),
        new("B+", 14, 2, 5),
        new("B-", 5, 0, 3),
        new("AB+", 8, 1, 3),
        new("AB-", 3, 0, 2),
        new("O+", 20, 3, 6),
        new("O-", 6, 1, 4)
    };

    public static async Task SeedAsync(AppDbContext db)
    {
        await SeedPharmacyAsync(db);
        await SeedBloodBankAsync(db);
    }

    public static async Task SeedPharmacyAsync(AppDbContext db)
    {
        var now = DateTime.UtcNow;
        var categories = await db.MedicineCategories.ToListAsync();
        var categoryLookup = BuildCategoryLookup(categories);

        foreach (var seed in MedicineCategories)
        {
            if (categoryLookup.ContainsKey(seed.NameEn))
                continue;

            var category = new MedicineCategory
            {
                NameEn = seed.NameEn,
                NameAr = seed.NameAr,
                DescriptionEn = seed.DescriptionEn,
                DescriptionAr = seed.DescriptionAr,
                IsActive = true,
                CreatedAt = now
            };

            db.MedicineCategories.Add(category);
            categoryLookup[seed.NameEn] = category;
        }

        if (db.ChangeTracker.HasChanges())
            await db.SaveChangesAsync();

        categories = await db.MedicineCategories.ToListAsync();
        categoryLookup = BuildCategoryLookup(categories);

        var existingMedicineNames = new HashSet<string>(
            await db.Medicines.Select(m => m.NameEn).ToListAsync(),
            StringComparer.OrdinalIgnoreCase);

        foreach (var seed in Medicines)
        {
            if (existingMedicineNames.Contains(seed.NameEn))
                continue;

            if (!categoryLookup.TryGetValue(seed.CategoryNameEn, out var category))
                continue;

            db.Medicines.Add(new Medicine
            {
                NameEn = seed.NameEn,
                NameAr = seed.NameAr,
                DescriptionEn = seed.DescriptionEn,
                DescriptionAr = seed.DescriptionAr,
                CategoryId = category.Id,
                DosageForm = seed.DosageForm,
                Strength = seed.Strength,
                Manufacturer = seed.Manufacturer,
                Price = seed.Price,
                StockQuantity = seed.StockQuantity,
                RequiresPrescription = seed.RequiresPrescription,
                IsActive = true,
                CreatedAt = now
            });
            existingMedicineNames.Add(seed.NameEn);
        }

        if (db.ChangeTracker.HasChanges())
            await db.SaveChangesAsync();
    }

    public static async Task SeedBloodBankAsync(AppDbContext db)
    {
        var now = DateTime.UtcNow;
        var inventories = await db.BloodInventories.ToListAsync();
        var inventoryLookup = inventories
            .GroupBy(i => i.BloodType, StringComparer.OrdinalIgnoreCase)
            .ToDictionary(g => g.Key, g => g.First(), StringComparer.OrdinalIgnoreCase);

        var inventoryIdsWithLogs = new HashSet<int>(
            await db.BloodInventoryLogs
                .Select(l => l.BloodInventoryId)
                .Distinct()
                .ToListAsync());

        foreach (var seed in BloodInventorySeeds)
        {
            if (!inventoryLookup.TryGetValue(seed.BloodType, out var inventory))
            {
                inventory = new BloodInventory
                {
                    BloodType = seed.BloodType,
                    AvailableUnits = seed.AvailableUnits,
                    ReservedUnits = seed.ReservedUnits,
                    MinimumRequiredUnits = seed.MinimumRequiredUnits,
                    LastUpdatedAt = now
                };

                db.BloodInventories.Add(inventory);
                AddSeedBloodInventoryLog(db, inventory, seed.AvailableUnits, now);
                continue;
            }

            var looksLikeUntouchedPlaceholder = inventory.AvailableUnits == 0
                && inventory.ReservedUnits == 0
                && !inventoryIdsWithLogs.Contains(inventory.Id);

            if (!looksLikeUntouchedPlaceholder)
                continue;

            inventory.AvailableUnits = seed.AvailableUnits;
            inventory.ReservedUnits = seed.ReservedUnits;
            inventory.MinimumRequiredUnits = seed.MinimumRequiredUnits;
            inventory.LastUpdatedAt = now;
            AddSeedBloodInventoryLog(db, inventory, seed.AvailableUnits, now);
        }

        if (db.ChangeTracker.HasChanges())
            await db.SaveChangesAsync();
    }

    private static Dictionary<string, MedicineCategory> BuildCategoryLookup(
        IEnumerable<MedicineCategory> categories) =>
        categories
            .GroupBy(c => c.NameEn, StringComparer.OrdinalIgnoreCase)
            .ToDictionary(g => g.Key, g => g.First(), StringComparer.OrdinalIgnoreCase);

    private static void AddSeedBloodInventoryLog(
        AppDbContext db,
        BloodInventory inventory,
        int newAvailableUnits,
        DateTime createdAt)
    {
        db.BloodInventoryLogs.Add(new BloodInventoryLog
        {
            BloodInventory = inventory,
            BloodType = inventory.BloodType,
            ChangeType = BloodInventoryChangeType.ManualAdjustment,
            UnitsChanged = newAvailableUnits,
            OldAvailableUnits = 0,
            NewAvailableUnits = newAvailableUnits,
            Reason = "Development seed blood inventory.",
            CreatedAt = createdAt
        });
    }

    private sealed record MedicineCategorySeed(
        string NameEn,
        string NameAr,
        string DescriptionEn,
        string DescriptionAr);

    private sealed record MedicineSeed(
        string NameEn,
        string NameAr,
        string DescriptionEn,
        string DescriptionAr,
        string CategoryNameEn,
        string DosageForm,
        string Strength,
        string Manufacturer,
        decimal Price,
        int StockQuantity,
        bool RequiresPrescription);

    private sealed record BloodInventorySeed(
        string BloodType,
        int AvailableUnits,
        int ReservedUnits,
        int MinimumRequiredUnits);
}
