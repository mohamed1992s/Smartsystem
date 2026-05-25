class Medicine {
  Medicine({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.categoryId,
    required this.categoryNameEn,
    required this.categoryNameAr,
    required this.dosageForm,
    required this.strength,
    required this.manufacturer,
    required this.price,
    required this.stockQuantity,
    required this.requiresPrescription,
    required this.isActive,
  });

  final int id;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final int categoryId;
  final String categoryNameEn;
  final String categoryNameAr;
  final String dosageForm;
  final String strength;
  final String manufacturer;
  final double price;
  final int stockQuantity;
  final bool requiresPrescription;
  final bool isActive;

  String get displayName => nameEn.isNotEmpty ? nameEn : nameAr;
  String get categoryName =>
      categoryNameEn.isNotEmpty ? categoryNameEn : categoryNameAr;
  bool get isInStock => stockQuantity > 0;

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] as int,
      nameEn: json['nameEn'] as String? ?? json['name'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? '',
      descriptionAr: json['descriptionAr'] as String? ?? '',
      categoryId: json['categoryId'] as int? ?? 0,
      categoryNameEn: json['categoryNameEn'] as String? ?? '',
      categoryNameAr: json['categoryNameAr'] as String? ?? '',
      dosageForm: json['dosageForm'] as String? ?? '',
      strength: json['strength'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      requiresPrescription: json['requiresPrescription'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toUpsertJson() => {
        'nameEn': nameEn,
        'nameAr': nameAr,
        'descriptionEn': descriptionEn,
        'descriptionAr': descriptionAr,
        'categoryId': categoryId,
        'dosageForm': dosageForm,
        'strength': strength,
        'manufacturer': manufacturer,
        'price': price,
        'stockQuantity': stockQuantity,
        'requiresPrescription': requiresPrescription,
        'isActive': isActive,
      };
}
