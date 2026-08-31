import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/enums.dart';

/// Bottom sheet for editing the dream's description, category, current stage
/// and challenges.
///
/// When a major change (category, stage or challenges) is made and a roadmap
/// already exists, the user is asked whether to keep or rebuild the roadmap —
/// completed progress is never destroyed without confirmation.
class EditDreamScreen extends StatefulWidget {
  const EditDreamScreen({super.key});

  @override
  State<EditDreamScreen> createState() => _EditDreamScreenState();
}

class _EditDreamScreenState extends State<EditDreamScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  DreamCategory? _category;
  CurrentStage? _stage;
  Set<DreamChallenge> _challenges = {};
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final controller = AppScope.of(context);
    final dream = controller.dream;
    _titleController = TextEditingController(text: dream?.title ?? '');
    _descriptionController = TextEditingController(
      text: dream?.description ?? '',
    );
    _category = dream?.category;
    _stage = dream?.currentStage;
    _challenges = {...?dream?.challenges};
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final controller = AppScope.of(context);
    final previousDream = controller.dream;
    final hadRoadmap = controller.hasRoadmap;

    // Detect whether a major, roadmap-affecting change was made.
    final majorChange =
        (_category != null && _category != previousDream?.category) ||
        (_stage != null && _stage != previousDream?.currentStage) ||
        !_sameChallenges(
          _challenges.toList(),
          previousDream?.challenges ?? const [],
        );

    setState(() => _saving = true);
    await controller.updateDream(
      title: title,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      category: _category,
      currentStage: _stage,
      challenges: _challenges.toList(),
    );

    // If a roadmap exists and a major change was made, offer to rebuild.
    if (hadRoadmap && majorChange && mounted) {
      final rebuild = await _promptRebuild(context);
      if (rebuild == true) {
        await controller.regenerateRoadmap();
      }
    }

    if (mounted) Navigator.of(context).pop();
  }

  bool _sameChallenges(List<DreamChallenge> a, List<DreamChallenge> b) {
    if (a.length != b.length) return false;
    return a.toSet().containsAll(b);
  }

  Future<bool?> _promptRebuild(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(AppStrings.dreamHasChangedTitle),
        content: const Text(AppStrings.dreamHasChangedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.keepCurrent),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.rebuildRoadmap),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppConstants.screenPaddingH,
        right: AppConstants.screenPaddingH,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppConstants.spacingXL,
        top: AppConstants.spacingXL,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.editDream,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingL),
            AppTextField(
              controller: _titleController,
              label: AppStrings.dreamInputLabel,
              hint: AppStrings.dreamInputHint,
              prefixIcon: Icons.flag_outlined,
            ),
            const SizedBox(height: AppConstants.spacingM),
            AppTextField(
              controller: _descriptionController,
              label: 'Tell us more (optional)',
              hint: 'Why does this dream matter to you?',
              prefixIcon: Icons.notes_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: AppConstants.spacingXL),
            _chipLabel(context, AppStrings.dreamCategoryTitle),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: DreamCategory.values
                  .map((c) => ChoiceChip(
                        label: Text('${c.emoji} ${c.label}'),
                        selected: _category == c,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _category = c),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            _chipLabel(context, AppStrings.dreamPositionTitle),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: CurrentStage.values
                  .map((s) => ChoiceChip(
                        label: Text(s.label),
                        selected: _stage == s,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _stage = s),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            _chipLabel(context, AppStrings.dreamChallengeTitle),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: DreamChallenge.values
                  .map((c) => ChoiceChip(
                        label: Text(c.label),
                        selected: _challenges.contains(c),
                        showCheckmark: false,
                        onSelected: (_) => setState(() {
                          if (!_challenges.remove(c)) _challenges.add(c);
                        }),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppConstants.spacingXXL),
            AppButton(
              label: AppStrings.save,
              icon: Icons.check,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
