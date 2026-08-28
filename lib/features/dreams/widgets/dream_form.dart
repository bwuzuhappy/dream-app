import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/mood_selector.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/dream_tag_chip.dart';
import '../../../models/dream.dart';

/// The data captured by [DreamForm] before it is persisted.
class DreamFormData {
  const DreamFormData({
    required this.title,
    required this.description,
    required this.mood,
    required this.tags,
  });

  final String title;
  final String description;
  final DreamMood mood;
  final List<String> tags;
}

/// Shared form used by both the Record and Edit dream screens to avoid
/// duplicating form logic.
class DreamForm extends StatefulWidget {
  const DreamForm({
    super.key,
    this.initialDream,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Dream? initialDream;
  final String submitLabel;
  final Future<bool> Function(DreamFormData data) onSubmit;

  @override
  State<DreamForm> createState() => _DreamFormState();
}

class _DreamFormState extends State<DreamForm> {
  static const int _titleMaxLength = 80;
  static const int _descriptionMaxLength = 4000;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DreamMood _mood;
  late final List<String> _tags;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDream;
    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _mood = initial?.mood ?? DreamMood.calm;
    _tags = List.of(initial?.tags ?? const []);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.titleRequired;
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.descriptionRequired;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    FocusScope.of(context).unfocus();

    final ok = await widget.onSubmit(
      DreamFormData(
        title: _title.text.trim(),
        description: _description.text.trim(),
        mood: _mood,
        tags: List.unmodifiable(_tags),
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (!ok) {
      // Keep the form contents intact so the user can retry.
      _showError();
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.saveError)));
  }

  Future<void> _addTag() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppStrings.newTagTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: AppStrings.tagHint),
            onSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text(AppStrings.add),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result == null || mounted == false) return;

    final normalized = _normalizeTag(result);
    if (normalized.isEmpty) return;
    if (_tags.any((t) => t.toLowerCase() == normalized.toLowerCase())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.duplicateTag)));
      return;
    }
    setState(() => _tags.add(normalized));
  }

  String _normalizeTag(String raw) {
    final trimmed = raw.trim();
    return RegExp(r'\s+').hasMatch(trimmed)
        ? trimmed.replaceAll(RegExp(r'\s+'), ' ')
        : trimmed;
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPaddingH,
                AppConstants.spacingL,
                AppConstants.screenPaddingH,
                AppConstants.spacingXL,
              ),
              children: [
                _fieldLabel(AppStrings.titleLabel),
                TextFormField(
                  controller: _title,
                  maxLength: _titleMaxLength,
                  validator: _validateTitle,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: AppStrings.titleHint,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                _fieldLabel(AppStrings.descriptionLabel),
                TextFormField(
                  controller: _description,
                  maxLength: _descriptionMaxLength,
                  validator: _validateDescription,
                  maxLines: 8,
                  minLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    hintText: AppStrings.descriptionHint,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                _fieldLabel(AppStrings.moodPrompt),
                const SizedBox(height: AppConstants.spacingS),
                MoodSelector(
                  selected: _mood,
                  onSelected: (mood) => setState(() => _mood = mood),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                _fieldLabel(AppStrings.tagsPrompt),
                const SizedBox(height: AppConstants.spacingS),
                Wrap(
                  spacing: AppConstants.spacingS,
                  runSpacing: AppConstants.spacingS,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final tag in _tags)
                      DreamTagChip(label: tag, onRemove: () => _removeTag(tag)),
                    _AddTagButton(onTap: _addTag),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPaddingH,
                AppConstants.spacingS,
                AppConstants.screenPaddingH,
                AppConstants.spacingL,
              ),
              child: AppButton(
                label: _saving ? AppStrings.saving : widget.submitLabel,
                icon: _saving ? null : Icons.check,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingS),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _AddTagButton extends StatelessWidget {
  const _AddTagButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingS,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.add, size: 16, color: AppColors.primary),
              SizedBox(width: 4),
              Text(
                '+ ${AppStrings.addTag}',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
