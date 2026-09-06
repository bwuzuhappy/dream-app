import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../models/learning_path.dart';
import 'learning_module_detail_screen.dart';
import 'widgets/learning_module_card.dart';

/// The user's full learning path: header with progress, the module checklist,
/// and actions to regenerate or reset the path (both require confirmation).
class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key, this.welcome = false});

  final bool welcome;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final path = controller.learningPath;

    if (path == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.learningPath)),
        body: const Center(child: Text(AppStrings.readyToBuildLearningPath)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.learningPath),
        actions: [
          IconButton(
            tooltip: AppStrings.regeneratePathLabel,
            onPressed: () => _confirmRegenerate(context),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          _PathHeader(path: path),
          if (welcome) ...[
            const SizedBox(height: AppConstants.spacingL),
            _DoneBanner(onClose: () => Navigator.of(context).maybePop()),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          Text(
            AppStrings.yourJourneyLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingM),
          for (var i = 0; i < path.modules.length; i++) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
              child: LearningModuleCard(
                module: path.modules[i],
                index: i,
                isCurrent: path.modules[i].id == path.currentModule?.id,
                onTap: () => Navigator.of(context).push(
                  appPageRoute(
                    LearningModuleDetailScreen(module: path.modules[i]),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          if (controller.learningCompletedModules > 0)
            OutlinedButton.icon(
              onPressed: () => _confirmReset(context),
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.resetLearningPath),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.textMuted),
              ),
            ),
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  Future<void> _confirmRegenerate(BuildContext context) async {
    final controller = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(AppStrings.regenerateLearningTitle),
        content: const Text(AppStrings.regenerateLearningBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.continueLearning),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await controller.regenerateLearningPath();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.learningPathRebuilt)),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(AppStrings.resetLearningTitle),
        content: const Text(AppStrings.resetLearningBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.resetAnyway),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await controller.resetLearningPath();
  }
}

class _PathHeader extends StatelessWidget {
  const _PathHeader({required this.path});

  final LearningPath path;

  @override
  Widget build(BuildContext context) {
    final pct = path.progressPercent;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(AppConstants.radiusL)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.yourLearningPathLabel.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  path.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                if (path.description != null && path.description!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    path.description!,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${path.completedModules} / ${path.totalModules} modules completed',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${pct.round()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingM),
                ProgressBar(progress: pct / 100, height: 8),
                const SizedBox(height: AppConstants.spacingM),
                Text(
                  AppStrings.learningStartedLanguage,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneBanner extends StatelessWidget {
  const _DoneBanner({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.success.withValues(alpha: 0.10),
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Text(
              'Your learning path is ready. Start learning your first module '
              'whenever you\'re ready.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(onPressed: onClose, child: const Text(AppStrings.done)),
        ],
      ),
    );
  }
}
