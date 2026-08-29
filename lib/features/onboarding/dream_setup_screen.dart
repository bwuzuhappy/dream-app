import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/enums.dart';

/// Third onboarding screen: collects the user's ambition, category, current
/// stage and the challenges they face.
class DreamSetupScreen extends StatefulWidget {
  const DreamSetupScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<DreamSetupScreen> createState() => _DreamSetupScreenState();
}

class _DreamSetupScreenState extends State<DreamSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dreamController = TextEditingController();
  final _descriptionController = TextEditingController();

  DreamCategory? _category;
  CurrentStage? _stage;
  final Set<DreamChallenge> _challenges = {};
  bool _saving = false;

  static const List<String> _examples = [
    'Become a software engineer',
    'Start my own business',
    'Become a doctor',
    'Study engineering abroad',
    'Build an app for my community',
    'Become a professional athlete',
  ];

  @override
  void dispose() {
    _dreamController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _useExample(String example) {
    setState(() => _dreamController.text = example);
  }

  void _toggleChallenge(DreamChallenge challenge) {
    setState(() {
      if (!_challenges.remove(challenge)) {
        _challenges.add(challenge);
      }
    });
  }

  Future<void> _finish() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final controller = AppScope.of(context);
    await controller.createDream(
      title: _dreamController.text,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      category: _category,
      currentStage: _stage,
      challenges: _challenges.toList(),
    );
    if (mounted) {
      setState(() => _saving = false);
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.dreamSetupTitle,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              AppStrings.dreamSetupSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(context, AppStrings.dreamInputLabel),
                      AppTextField(
                        controller: _dreamController,
                        label: AppStrings.dreamInputLabel,
                        hint: AppStrings.dreamInputHint,
                        prefixIcon: Icons.flag_outlined,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return 'Tell us what you want to achieve';
                          if (v.length > 80) return 'Keep it short and clear';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      Text(
                        AppStrings.dreamExamplesTitle,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      Wrap(
                        spacing: AppConstants.spacingS,
                        runSpacing: AppConstants.spacingS,
                        children: _examples
                            .map(
                              (e) => ActionChip(
                                label: Text(e),
                                onPressed: () => _useExample(e),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: AppConstants.spacingL),
                      AppTextField(
                        controller: _descriptionController,
                        label: 'Tell us more (optional)',
                        hint: 'Why does this dream matter to you?',
                        prefixIcon: Icons.notes_outlined,
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppConstants.spacingXL),
                      _sectionTitle(context, AppStrings.dreamCategoryTitle),
                      _selectionWrap(
                        entries: DreamCategory.values
                            .map((c) => (label: '${c.emoji} ${c.label}', value: c))
                            .toList(),
                        selected: (value) => _category == value,
                        onTap: (value) =>
                            setState(() => _category = value),
                      ),
                      const SizedBox(height: AppConstants.spacingXL),
                      _sectionTitle(context, AppStrings.dreamPositionTitle),
                      _selectionWrap(
                        entries: CurrentStage.values
                            .map((s) => (label: s.label, value: s))
                            .toList(),
                        selected: (value) => _stage == value,
                        onTap: (value) => setState(() => _stage = value),
                      ),
                      const SizedBox(height: AppConstants.spacingXL),
                      _sectionTitle(context, AppStrings.dreamChallengeTitle),
                      Text(
                        AppStrings.dreamChallengeSubtitle,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      _selectionWrap(
                        entries: DreamChallenge.values
                            .map((c) => (label: c.label, value: c))
                            .toList(),
                        selected: _challenges.contains,
                        onTap: _toggleChallenge,
                      ),
                      const SizedBox(height: AppConstants.spacingXXL),
                    ],
                  ),
                ),
              ),
            ),
            AppButton(
              label: AppStrings.done,
              icon: Icons.check,
              loading: _saving,
              onPressed: _finish,
            ),
            const SizedBox(height: AppConstants.spacingL),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _selectionWrap<T>({
    required List<({String label, T value})> entries,
    required bool Function(T) selected,
    required ValueChanged<T> onTap,
  }) {
    return Wrap(
      spacing: AppConstants.spacingS,
      runSpacing: AppConstants.spacingS,
      children: entries.map((entry) {
        final isSelected = selected(entry.value);
        return ChoiceChip(
          label: Text(entry.label),
          selected: isSelected,
          onSelected: (_) => onTap(entry.value),
          showCheckmark: false,
        );
      }).toList(),
    );
  }
}