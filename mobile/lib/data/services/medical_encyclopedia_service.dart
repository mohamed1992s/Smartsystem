import '../../core/network/api_client.dart';
import '../../domain/models/medical_article_category_model.dart';
import '../../domain/models/medical_article_model.dart';

class MedicalEncyclopediaService {
  MedicalEncyclopediaService(this._client);
  final ApiClient _client;

  Future<List<MedicalArticleCategory>> getMedicalArticleCategories() {
    return _client.getJson<List<MedicalArticleCategory>>(
      '/api/medical-encyclopedia/categories',
      fromJson: (data) =>
          _asList(data).map(MedicalArticleCategory.fromJson).toList(),
    );
  }

  Future<List<MedicalArticle>> getMedicalArticles({
    String? search,
    int? categoryId,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };
    final safeSearch = search?.trim();
    if (safeSearch != null && safeSearch.isNotEmpty) {
      query['search'] = safeSearch;
    }
    if (categoryId != null && categoryId > 0) {
      query['categoryId'] = categoryId;
    }

    return _client.getJson<List<MedicalArticle>>(
      '/api/medical-encyclopedia/articles',
      query: query,
      fromJson: (data) => _asList(data).map(MedicalArticle.fromJson).toList(),
    );
  }

  Future<MedicalArticle> getMedicalArticleDetails(int id) {
    return _client.getJson<MedicalArticle>(
      '/api/medical-encyclopedia/articles/$id',
      fromJson: (data) => MedicalArticle.fromJson(_asMap(data)),
    );
  }

  Future<MedicalArticle> createMedicalArticle(
    MedicalArticleUpsertRequest request,
  ) {
    return _client.postJson<MedicalArticle>(
      '/api/medical-encyclopedia/articles',
      body: request.toJson(),
      fromJson: (data) => MedicalArticle.fromJson(_asMap(data)),
    );
  }

  Future<MedicalArticle> updateMedicalArticle(
    int id,
    MedicalArticleUpsertRequest request,
  ) {
    return _client.putJson<MedicalArticle>(
      '/api/medical-encyclopedia/articles/$id',
      body: request.toJson(),
      fromJson: (data) => MedicalArticle.fromJson(_asMap(data)),
    );
  }

  Future<MedicalArticle> publishMedicalArticle(int id) {
    return _client.patchJson<MedicalArticle>(
      '/api/medical-encyclopedia/articles/$id/publish',
      fromJson: (data) => MedicalArticle.fromJson(_asMap(data)),
    );
  }

  Future<MedicalArticle> unpublishMedicalArticle(int id) {
    return _client.patchJson<MedicalArticle>(
      '/api/medical-encyclopedia/articles/$id/unpublish',
      fromJson: (data) => MedicalArticle.fromJson(_asMap(data)),
    );
  }

  Future<void> deleteMedicalArticle(int id) {
    return _client.deleteJson<void>(
      '/api/medical-encyclopedia/articles/$id',
      fromJson: (_) {},
    );
  }

  Future<List<MedicalArticle>> getMyMedicalArticles() {
    return _client.getJson<List<MedicalArticle>>(
      '/api/medical-encyclopedia/doctor/my-articles',
      fromJson: (data) => _asList(data).map(MedicalArticle.fromJson).toList(),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return const <String, dynamic>{};
}

List<Map<String, dynamic>> _asList(Object? value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value.map(_asMap).toList();
}
