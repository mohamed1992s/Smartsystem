import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error/api_exception.dart';
import '../../core/providers.dart';
import '../../domain/models/medical_article_category_model.dart';
import '../../domain/models/medical_article_model.dart';
import 'medical_encyclopedia_providers.dart';

class CreateEditMedicalArticleScreen extends ConsumerStatefulWidget {
  const CreateEditMedicalArticleScreen({super.key, this.articleId});

  final int? articleId;

  @override
  ConsumerState<CreateEditMedicalArticleScreen> createState() =>
      _CreateEditMedicalArticleScreenState();
}

class _CreateEditMedicalArticleScreenState
    extends ConsumerState<CreateEditMedicalArticleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _content = TextEditingController();
  final _tags = TextEditingController();
  final _coverImageUrl = TextEditingController();

  int? _categoryId;
  bool _publish = false;
  int? _seededArticleId;
  bool _saving = false;

  bool get _isEdit => widget.articleId != null;

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _content.dispose();
    _tags.dispose();
    _coverImageUrl.dispose();
    super.dispose();
  }

  void _seed(MedicalArticle article) {
    if (_seededArticleId == article.id) return;
    _seededArticleId = article.id;
    _title.text = article.title;
    _summary.text = article.summary ?? '';
    _content.text = article.content ?? '';
    _tags.text = article.tags ?? '';
    _coverImageUrl.text = article.coverImageUrl ?? '';
    _categoryId = article.categoryId;
    _publish = article.isPublished;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(medicalArticleCategoriesProvider);
    final article = widget.articleId == null
        ? null
        : ref.watch(medicalArticleDetailsProvider(widget.articleId!));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Article' : 'Create Article'),
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _EditorError(
          message: e.toString(),
          onRetry: () => ref.invalidate(medicalArticleCategoriesProvider),
        ),
        data: (categoryList) {
          if (article == null) {
            return _buildForm(categoryList);
          }
          return article.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _EditorError(
              message: e.toString(),
              onRetry: () => ref.invalidate(
                medicalArticleDetailsProvider(widget.articleId!),
              ),
            ),
            data: (item) {
              _seed(item);
              return _buildForm(categoryList);
            },
          );
        },
      ),
    );
  }

  Widget _buildForm(List<MedicalArticleCategory> categories) {
    if (categories.isEmpty) {
      return const _NoCategories();
    }

    if (_categoryId == null ||
        !categories.any((category) => category.id == _categoryId)) {
      _categoryId = categories.first.id;
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _summary,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Summary'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final category in categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.displayName),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _categoryId = value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _content,
            minLines: 8,
            maxLines: 16,
            decoration: const InputDecoration(
              labelText: 'Content',
              alignLabelWithHint: true,
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _tags,
            decoration: const InputDecoration(
              labelText: 'Tags',
              hintText: 'diabetes, prevention, nutrition',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _coverImageUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Cover image URL',
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Publish article'),
            subtitle: const Text('Published articles are visible to patients.'),
            value: _publish,
            onChanged: (value) => setState(() => _publish = value),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving...' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final categoryId = _categoryId;
    if (categoryId == null) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final request = MedicalArticleUpsertRequest(
      title: _title.text.trim(),
      summary: _summary.text.trim(),
      content: _content.text.trim(),
      categoryId: categoryId,
      coverImageUrl: _coverImageUrl.text.trim(),
      tags: _tags.text.trim(),
      isPublished: _publish,
    );

    try {
      if (_isEdit) {
        await ref
            .read(medicalEncyclopediaServiceProvider)
            .updateMedicalArticle(widget.articleId!, request);
        ref.invalidate(medicalArticleDetailsProvider(widget.articleId!));
      } else {
        await ref
            .read(medicalEncyclopediaServiceProvider)
            .createMedicalArticle(request);
      }
      ref.invalidate(doctorMedicalArticlesProvider);
      ref.invalidate(medicalArticleCategoriesProvider);
      if (!mounted) return;
      context.pop();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }
}

class _EditorError extends StatelessWidget {
  const _EditorError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: scheme.error, size: 34),
                const SizedBox(height: 10),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton.tonal(
                  onPressed: onRetry,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoCategories extends StatelessWidget {
  const _NoCategories();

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
                Icon(Icons.category_outlined, color: scheme.primary, size: 42),
                const SizedBox(height: 10),
                Text(
                  'No categories available',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Create a medical article category from the API first.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
