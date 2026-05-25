import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/medical_article_category_model.dart';
import '../../domain/models/medical_article_model.dart';
import 'medical_encyclopedia_providers.dart';

class MedicalEncyclopediaHomeScreen extends ConsumerStatefulWidget {
  const MedicalEncyclopediaHomeScreen({super.key});

  @override
  ConsumerState<MedicalEncyclopediaHomeScreen> createState() =>
      _MedicalEncyclopediaHomeScreenState();
}

class _MedicalEncyclopediaHomeScreenState
    extends ConsumerState<MedicalEncyclopediaHomeScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  int? _categoryId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearch() {
    setState(() => _search = _searchCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final query = MedicalArticlesQuery(
      search: _search.isEmpty ? null : _search,
      categoryId: _categoryId,
    );
    final categories = ref.watch(medicalArticleCategoriesProvider);
    final articles = ref.watch(medicalArticlesProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text('Medical Encyclopedia')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(medicalArticleCategoriesProvider);
          ref.invalidate(medicalArticlesProvider(query));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _applySearch(),
              decoration: InputDecoration(
                hintText: 'Search trusted articles',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: _applySearch,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _CategoryStrip(
              value: categories,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
              onRetry: () => ref.invalidate(medicalArticleCategoriesProvider),
            ),
            const SizedBox(height: 22),
            Text(
              _categoryId == null ? 'Published articles' : 'Filtered articles',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            _ArticleList(
              value: articles,
              onRetry: () => ref.invalidate(medicalArticlesProvider(query)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.value,
    required this.selectedId,
    required this.onSelected,
    required this.onRetry,
  });

  final AsyncValue<List<MedicalArticleCategory>> value;
  final int? selectedId;
  final ValueChanged<int?> onSelected;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const SizedBox(
        height: 44,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (e, _) => _InlineError(message: e.toString(), onRetry: onRetry),
      data: (items) {
        if (items.isEmpty) {
          return const _EmptyPanel(
            icon: Icons.menu_book_outlined,
            title: 'No categories yet',
            message: 'Medical categories will appear here.',
          );
        }
        return SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ChoiceChip(
                  label: const Text('All'),
                  selected: selectedId == null,
                  onSelected: (_) => onSelected(null),
                );
              }
              final category = items[index - 1];
              return ChoiceChip(
                label: Text(
                  category.articleCount > 0
                      ? '${category.displayName} (${category.articleCount})'
                      : category.displayName,
                ),
                selected: selectedId == category.id,
                onSelected: (_) => onSelected(category.id),
              );
            },
          ),
        );
      },
    );
  }
}

class _ArticleList extends StatelessWidget {
  const _ArticleList({required this.value, required this.onRetry});

  final AsyncValue<List<MedicalArticle>> value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _InlineError(message: e.toString(), onRetry: onRetry),
      data: (items) {
        if (items.isEmpty) {
          return const _EmptyPanel(
            icon: Icons.article_outlined,
            title: 'No articles found',
            message: 'Try another search or category.',
          );
        }
        return Column(
          children: [
            for (final article in items) ...[
              _ArticleCard(article: article),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final MedicalArticle article;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () =>
            context.push('/medical-encyclopedia/articles/${article.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ArticleThumb(url: article.coverImageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if ((article.summary ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        article.summary!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniChip(
                          icon: Icons.category_outlined,
                          label: article.categoryName,
                        ),
                        if ((article.authorDoctorName ?? '').trim().isNotEmpty)
                          _MiniChip(
                            icon: Icons.medical_services_outlined,
                            label: 'Dr. ${article.authorDoctorName}',
                          ),
                        _MiniChip(
                          icon: Icons.visibility_outlined,
                          label: '${article.viewCount}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleThumb extends StatelessWidget {
  const _ArticleThumb({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safeUrl = url?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 72,
        height: 72,
        child: safeUrl == null || safeUrl.isEmpty
            ? ColoredBox(
                color: scheme.primary.withValues(alpha: 0.1),
                child: Icon(Icons.menu_book_outlined, color: scheme.primary),
              )
            : Image.network(
                safeUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => ColoredBox(
                  color: scheme.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.menu_book_outlined, color: scheme.primary),
                ),
              ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: scheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: scheme.error),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(icon, size: 36, color: scheme.primary),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
