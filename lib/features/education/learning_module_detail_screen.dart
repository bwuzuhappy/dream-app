import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/learning_module.dart';
import '../../models/learning_resource.dart';
import 'widgets/education_category_chip.dart';

/// Detail view for a single learning module with "Mark Complete" that unlocks
/// the next module and updates learning/skill progress.
class LearningModuleDetailScreen extends StatefulWidget {
  const LearningModuleDetailScreen({super.key, required this.module});

  final LearningModule module;

  @override
  State<LearningModuleDetailScreen> createState() =>
      _LearningModuleDetailScreenState();
}

class _LearningModuleDetailScreenState extends State<LearningModuleDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final path = controller.learningPath;

    // Resolve the live module so completion state stays fresh.
    final live = (path?.modules.firstWhere(
              (m) => m.id == widget.module.id,
              orElse: () => widget.module,
            )) ??
        widget.module;

    final isCompleted = live.isCompleted;
    final isCurrent = path?.currentModule?.id == live.id;
    final index = (path?.modules ?? []).indexWhere((m) => m.id == live.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.moduleLabel} ${_two(index + 1)}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingS),
          Row(
            children: [
              if (isCurrent)
                _Badge(
                  text: 'NEXT MODULE',
                  color: AppColors.primary,
                  background: AppColors.primary.withValues(alpha: 0.16),
                )
              else if (isCompleted)
                _Badge(
                  text: 'COMPLETED',
                  color: AppColors.success,
                  background: AppColors.success.withValues(alpha: 0.14),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            live.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              if (live.level != null)
                EducationCategoryChip(label: live.level!.label),
              if (live.skill != null)
                EducationCategoryChip(
                  label: live.skill!,
                  icon: Icons.bolt_outlined,
                  color: AppColors.accentBlue,
                ),
            ],
          ),
          if (live.estimatedMinutes != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '${AppStrings.estimatedEffort}: '
                  '${live.estimatedMinutes} minutes',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              AppStrings.estimatedAndNotGuaranteed,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
          if (live.description != null && live.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            _Section(
              title: AppStrings.whyThisMattersLearn,
              child: Text(
                live.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
          _Section(
            title: AppStrings.whatYoullLearn,
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, size: 18, color: AppColors.primary),
                const SizedBox(width: AppConstants.spacingS),
                Expanded(
                  child: Text(
                    'This module builds: ${live.skill ?? 'relevant knowledge'}. '
                    'Complete it to move your learning forward.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (live.resources.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.resources,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            for (final resource in live.resources)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: _ResourceRow(resource: resource),
              ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
          if (isCompleted)
            OutlinedButton.icon(
              onPressed: () => controller.toggleModule(live),
              icon: const Icon(Icons.undo),
              label: const Text('Undo complete'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.textMuted),
              ),
            )
          else
            AppButton(
              label: AppStrings.markModuleComplete,
              icon: Icons.check,
              type: isCurrent ? AppButtonType.primary : AppButtonType.secondary,
              onPressed: isCurrent ? () => _complete(live) : null,
            ),
          if (!isCurrent && !isCompleted) ...[
            const SizedBox(height: AppConstants.spacingM),
            Text(
              'Complete the current module first to unlock this one.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  Future<void> _complete(LearningModule module) async {
    final controller = AppScope.of(context);
    final path = controller.learningPath;
    final hadNext = (path != null && module.order < path.totalModules - 1);

    await controller.toggleModule(module);
    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(AppStrings.niceWork),
        content: Text(
          'You\'ve completed:\n${module.title}\n\n'
          '${hadNext ? AppStrings.nextModuleUnlocked : AppStrings.learningPathComplete}\n'
          '${AppStrings.learningStartedLanguage}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.done),
          ),
        ],
      ),
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, required this.background});

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(50)),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          child,
        ],
      ),
    );
  }
}

/// A single learning resource row with an "Explore" action. Because the sample
/// dataset does not yet contain verified links, tapping Explore shows an honest
/// placeholder instead of an invalid link.
class _ResourceRow extends StatelessWidget {
  const _ResourceRow({required this.resource});

  final LearningResource resource;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(_iconFor(resource.type?.label),
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: AppConstants.spacingS,
                  runSpacing: 4,
                  children: [
                    if (resource.type != null)
                      EducationCategoryChip(
                        label: resource.type!.label,
                        outlined: true,
                        color: AppColors.accentBlue,
                      ),
                    EducationCategoryChip(
                      label: resource.isFree ? 'Free' : 'Paid',
                      color: resource.isFree ? AppColors.success : AppColors.warning,
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showPlaceholder(context),
            child: const Text(AppStrings.explore),
          ),
        ],
      ),
    );
  }

  void _showPlaceholder(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resource.hasUrl
              ? 'Opening ${resource.title}…'
              : 'This is sample content. Verified links will be added later.',
        ),
      ),
    );
  }

  IconData _iconFor(String? type) {
    switch (type) {
      case 'Video':
        return Icons.play_circle_outline;
      case 'Book':
        return Icons.menu_book_outlined;
      case 'Article':
        return Icons.article_outlined;
      case 'Practice':
        return Icons.edit_note;
      case 'Project':
        return Icons.construction_outlined;
      case 'Documentation':
        return Icons.description_outlined;
      default:
        return Icons.school_outlined;
    }
  }
}
