import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../core/widgets/async_view.dart';
import '../../domain/models/medical_article_model.dart';
import 'medical_encyclopedia_providers.dart';

class DoctorMedicalArticlesScreen extends ConsumerWidget {
  const DoctorMedicalArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(doctorMedicalArticlesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Articles'),
        actions: [
          IconButton(
            tooltip: 'Add article',
            onPressed: () => context.push('/doctor/medical-articles/create'),
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add article',
        onPressed: () => context.push('/doctor/medical-articles/create'),
        child: const Icon(Icons.add),
      ),
      body: AsyncView<List<MedicalArticle>>(
        value: articles,
        onRetry: () => ref.invalidate(doctorMedicalArticlesProvider),
        data: (items) {
          if (items.isEmpty) {
            return const _EmptyArticles();
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(doctorMedicalArticlesProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final article = items[index];
                return _DoctorArticleCard(
                  article: article,
                  onEdit: () => context.push(
                    '/doctor/medical-articles/${article.id}/edit',
                  ),
                  onPublishToggle: () => _togglePublish(context, ref, article),
                  onDelete: () => _delete(context, ref, article),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _togglePublish(
    BuildContext context,
    WidgetRef ref,
    MedicalArticle article,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (article.isPublished) {
        await ref
            .read(medicalEncyclopediaServiceProvider)
            .unpublishMedicalArticle(article.id);
      } else {
        await ref
            .read(medicalEncyclopediaServiceProvider)
            .publishMedicalArticle(article.id);
      }
      ref.invalidate(doctorMedicalArticlesProvider);
      ref.invalidate(medicalArticleDetailsProvider(article.id));
      messenger.showSnackBar(
        SnackBar(
          content: Text(article.isPublished
              ? 'Article unpublished.'
              : 'Article published.'),
        ),
      );
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    MedicalArticle article,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete article'),
        content: Text('Delete "${article.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(medicalEncyclopediaServiceProvider)
          .deleteMedicalArticle(article.id);
      ref.invalidate(doctorMedicalArticlesProvider);
      messenger.showSnackBar(const SnackBar(content: Text('Article deleted.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class _DoctorArticleCard extends StatelessWidget {
  const _DoctorArticleCard({
    required this.article,
    required this.onEdit,
    required this.onPublishToggle,
    required this.onDelete,
  });

  final MedicalArticle article;
  final VoidCallback onEdit;
  final VoidCallback onPublishToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final date = article.updatedAt ?? article.createdAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(isPublished: article.isPublished),
              ],
            ),
            if ((article.summary ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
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
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 16),
                  label: Text(article.categoryName),
                ),
                Chip(
                  avatar: const Icon(Icons.visibility_outlined, size: 16),
                  label: Text('${article.viewCount} views'),
                ),
                Chip(
                  avatar: const Icon(Icons.event_outlined, size: 16),
                  label: Text(DateFormat.yMMMd().format(date.toLocal())),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onPublishToggle,
                    icon: Icon(
                      article.isPublished
                          ? Icons.visibility_off_outlined
                          : Icons.publish_outlined,
                    ),
                    label: Text(article.isPublished ? 'Unpublish' : 'Publish'),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.isPublished});

  final bool isPublished;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isPublished ? Colors.green : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPublished ? 'Published' : 'Draft',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyArticles extends StatelessWidget {
  const _EmptyArticles();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.article_outlined, size: 42, color: scheme.primary),
                const SizedBox(height: 10),
                Text(
                  'No articles yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Create an educational article for patients.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      context.push('/doctor/medical-articles/create'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add article'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
