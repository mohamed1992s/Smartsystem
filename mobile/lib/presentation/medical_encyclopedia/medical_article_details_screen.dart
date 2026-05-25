import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/async_view.dart';
import '../../domain/models/medical_article_model.dart';
import 'medical_encyclopedia_providers.dart';

class MedicalArticleDetailsScreen extends ConsumerWidget {
  const MedicalArticleDetailsScreen({super.key, required this.articleId});

  final int articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(medicalArticleDetailsProvider(articleId));
    return Scaffold(
      appBar: AppBar(title: const Text('Article')),
      body: AsyncView<MedicalArticle>(
        value: article,
        onRetry: () => ref.invalidate(medicalArticleDetailsProvider(articleId)),
        data: (item) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if ((item.coverImageUrl ?? '').trim().isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    item.coverImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _ImageFallback(),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Text(
              item.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if ((item.summary ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                item.summary!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
              ),
            ],
            const SizedBox(height: 14),
            _MetaWrap(article: item),
            const SizedBox(height: 14),
            const _Disclaimer(),
            const SizedBox(height: 20),
            _ArticleContent(content: item.content ?? ''),
            if (item.tagList.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in item.tagList) Chip(label: Text(tag)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaWrap extends StatelessWidget {
  const _MetaWrap({required this.article});

  final MedicalArticle article;

  @override
  Widget build(BuildContext context) {
    final date = article.publishedAt ?? article.createdAt;
    final formatted = DateFormat.yMMMd().format(date.toLocal());
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _MetaChip(icon: Icons.category_outlined, label: article.categoryName),
        if ((article.authorDoctorName ?? '').trim().isNotEmpty)
          _MetaChip(
            icon: Icons.medical_services_outlined,
            label: 'Dr. ${article.authorDoctorName}',
          ),
        _MetaChip(icon: Icons.event_outlined, label: formatted),
        _MetaChip(
          icon: Icons.visibility_outlined,
          label: '${article.viewCount} views',
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: scheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: scheme.tertiary),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'This content is for educational purposes only and does not replace medical consultation.',
              style: TextStyle(fontWeight: FontWeight.w600, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleContent extends StatelessWidget {
  const _ArticleContent({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final paragraphs = content
        .split(RegExp(r'\n\s*\n'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (paragraphs.isEmpty) {
      return Text(
        content,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final paragraph in paragraphs) ...[
          Text(
            paragraph,
            style:
                Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.primary.withValues(alpha: 0.1),
      child: Icon(
        Icons.menu_book_outlined,
        color: scheme.primary,
        size: 48,
      ),
    );
  }
}
