import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/goal_card.dart';
import '../../core/widgets/section_header.dart';
import '../../models/dream.dart';
import '../../models/enums.dart';

/// My Dream tab: the stored ambition in detail + the roadmap.
class MyDreamScreen extends StatelessWidget {
  const MyDreamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final dream = controller.dream;
    final goals = controller.goals;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          if (dream == null)
            const _EmptyDream()
          else ...[
            _DreamCard(
              dream: dream,
              onEdit: () => _showEditSheet(context),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            SectionHeader(
              title: AppStrings.yourPath,
              actionText: goals.length.toString(),
            ),
            const SizedBox(height: AppConstants.spacingM),
            for (final goal in goals)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: GoalCard(
                  goal: goal,
                  onToggle: () => controller.toggleGoal(goal),
                ),
              ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _EditDreamSheet(),
    );
  }
}

class _EmptyDream extends StatelessWidget {
  const _EmptyDream();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.flag_outlined,
              size: 40, color: AppColors.primary),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.noDreamYetTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.noDreamYetBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DreamCard extends StatelessWidget {
  const _DreamCard({required this.dream, required this.onEdit});

  final Dream dream;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  dream.title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: AppStrings.editDream,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          if (dream.description != null && dream.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              dream.description!,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          _FactRow(
            icon: Icons.category_outlined,
            label: AppStrings.category,
            value: dream.category?.label ?? AppStrings.notSet,
          ),
          const SizedBox(height: AppConstants.spacingM),
          _FactRow(
            icon: Icons.where_to_vote_outlined,
            label: AppStrings.currentStage,
            value: dream.currentStage?.label ?? AppStrings.notSet,
          ),
          if (dream.challenges.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingM),
            _FactRow(
              icon: Icons.help_outline,
              label: AppStrings.mainChallenges,
              value: '',
            ),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: dream.challenges
                  .map(
                    (c) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        c.label,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onBackground,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (value.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EditDreamSheet extends StatefulWidget {
  const _EditDreamSheet();

  @override
  State<_EditDreamSheet> createState() => _EditDreamSheetState();
}

class _EditDreamSheetState extends State<_EditDreamSheet> {
  late final TextEditingController _titleController;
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
    _category = dream?.category;
    _stage = dream?.currentStage;
    _challenges = {...?dream?.challenges};
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    setState(() => _saving = true);
    final controller = AppScope.of(context);
    await controller.updateDream(
      title: title,
      category: _category,
      currentStage: _stage,
      challenges: _challenges.toList(),
    );
    if (mounted) Navigator.of(context).pop();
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