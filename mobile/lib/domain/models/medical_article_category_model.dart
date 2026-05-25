class MedicalArticleCategory {
  MedicalArticleCategory({
    required this.id,
    required this.nameEn,
    this.nameAr,
    this.descriptionEn,
    this.descriptionAr,
    required this.articleCount,
  });

  final int id;
  final String nameEn;
  final String? nameAr;
  final String? descriptionEn;
  final String? descriptionAr;
  final int articleCount;

  String get displayName {
    final english = nameEn.trim();
    if (english.isNotEmpty) return english;
    return nameAr?.trim() ?? '';
  }

  factory MedicalArticleCategory.fromJson(Map<String, dynamic> json) {
    return MedicalArticleCategory(
      id: _asInt(json['id']),
      nameEn: json['nameEn'] as String? ?? '',
      nameAr: json['nameAr'] as String?,
      descriptionEn: json['descriptionEn'] as String?,
      descriptionAr: json['descriptionAr'] as String?,
      articleCount: _asInt(json['articleCount']),
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
