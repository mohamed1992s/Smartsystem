class MedicalArticle {
  MedicalArticle({
    required this.id,
    required this.title,
    this.summary,
    this.content,
    required this.categoryId,
    required this.categoryName,
    this.authorDoctorId,
    this.authorDoctorName,
    this.coverImageUrl,
    this.tags,
    required this.isPublished,
    this.publishedAt,
    required this.viewCount,
    required this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String? summary;
  final String? content;
  final int categoryId;
  final String categoryName;
  final int? authorDoctorId;
  final String? authorDoctorName;
  final String? coverImageUrl;
  final String? tags;
  final bool isPublished;
  final DateTime? publishedAt;
  final int viewCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  List<String> get tagList {
    final raw = tags?.trim();
    if (raw == null || raw.isEmpty) return const [];
    return raw
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
  }

  factory MedicalArticle.fromJson(Map<String, dynamic> json) {
    return MedicalArticle(
      id: _asInt(json['id']),
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String?,
      content: json['content'] as String?,
      categoryId: _asInt(json['categoryId']),
      categoryName: json['categoryName'] as String? ?? '',
      authorDoctorId: _asNullableInt(json['authorDoctorId']),
      authorDoctorName: json['authorDoctorName'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      tags: json['tags'] as String?,
      isPublished: json['isPublished'] as bool? ?? false,
      publishedAt: _asDate(json['publishedAt']),
      viewCount: _asInt(json['viewCount']),
      createdAt:
          _asDate(json['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: _asDate(json['updatedAt']),
    );
  }
}

class MedicalArticleUpsertRequest {
  MedicalArticleUpsertRequest({
    required this.title,
    this.summary,
    required this.content,
    required this.categoryId,
    this.coverImageUrl,
    this.tags,
    required this.isPublished,
  });

  final String title;
  final String? summary;
  final String content;
  final int categoryId;
  final String? coverImageUrl;
  final String? tags;
  final bool isPublished;

  Map<String, dynamic> toJson() => {
        'title': title,
        'summary': _nullIfBlank(summary),
        'content': content,
        'categoryId': categoryId,
        'coverImageUrl': _nullIfBlank(coverImageUrl),
        'tags': _nullIfBlank(tags),
        'isPublished': isPublished,
      };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

DateTime? _asDate(Object? value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

String? _nullIfBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
