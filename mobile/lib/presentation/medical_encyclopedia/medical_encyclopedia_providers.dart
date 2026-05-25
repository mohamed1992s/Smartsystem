import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/models/medical_article_category_model.dart';
import '../../domain/models/medical_article_model.dart';

class MedicalArticlesQuery {
  const MedicalArticlesQuery({
    this.search,
    this.categoryId,
    this.page = 1,
    this.pageSize = 20,
  });

  final String? search;
  final int? categoryId;
  final int page;
  final int pageSize;

  @override
  bool operator ==(Object other) {
    return other is MedicalArticlesQuery &&
        other.search == search &&
        other.categoryId == categoryId &&
        other.page == page &&
        other.pageSize == pageSize;
  }

  @override
  int get hashCode => Object.hash(search, categoryId, page, pageSize);
}

final medicalArticleCategoriesProvider =
    FutureProvider.autoDispose<List<MedicalArticleCategory>>((ref) {
  return ref
      .watch(medicalEncyclopediaServiceProvider)
      .getMedicalArticleCategories();
});

final medicalArticlesProvider = FutureProvider.autoDispose
    .family<List<MedicalArticle>, MedicalArticlesQuery>((ref, query) {
  return ref.watch(medicalEncyclopediaServiceProvider).getMedicalArticles(
        search: query.search,
        categoryId: query.categoryId,
        page: query.page,
        pageSize: query.pageSize,
      );
});

final medicalArticleDetailsProvider =
    FutureProvider.autoDispose.family<MedicalArticle, int>((ref, id) {
  return ref
      .watch(medicalEncyclopediaServiceProvider)
      .getMedicalArticleDetails(id);
});

final doctorMedicalArticlesProvider =
    FutureProvider.autoDispose<List<MedicalArticle>>((ref) {
  return ref.watch(medicalEncyclopediaServiceProvider).getMyMedicalArticles();
});
