import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dream_scope.dart';
import '../../core/widgets/dream_tag_chip.dart';
import '../../models/dream.dart';
import '../analysis/dream_analysis_screen.dart';
import 'edit_dream_screen.dart';

/// Displays the full details of a recorded dream, with edit/delete actions
/// and the AI analysis entry point.
class DreamDetailScreen extends StatelessWidget {
  const DreamDetailScreen({super.key, required this.dreamId});

  final String dreamId;

  @override
  Widget build(BuildContext context) {
    final controller = DreamScope.of(context);
    final Dream? dream = controller.getDreamById(dreamId);
    final analysisController = DreamScope.analysisOf(context);
    final hasAnalysis = analysisController.hasAnalysis(dreamId);

    if (dream == null) {
      // The dream no longer exists (was deleted elsewhere).
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This dream no longer exists.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dreamLabel),
        actions: [
          _MoreMenu(dream: dream),
          const SizedBox(width: AppConstants.spacingS),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.screenPaddingH,
            AppConstants.spacingS,
            AppConstants.screenPaddingH,
            AppConstants.spacingXXL,
          ),
          children: [
            _buildMoodBanner(context, dream),
            const SizedBox(height: AppConstants.spacingXL),
            _entryRow(
              context,
              icon: Icons.calendar_today_outlined,
              label: AppStrings.dateLabel,
              value: DateTimeFormat.full(dream.createdAt),
            ),
            const SizedBox(height: AppConstants.spacingL),
            _entryRow(
              context,
              icon: dream.mood.icon,
              iconColor: dream.mood.color,
              label: AppStrings.moodLabel,
              value: dream.mood.label,
            ),
            if (dream.tags.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingL),
              _tagsSection(context, dream),
            ],
            const SizedBox(height: AppConstants.spacingXXL),
            _buildSectionHeader(context, AppStrings.dreamLabel),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              dream.description,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: AppConstants.spacingXXL),
            _buildAnalysisSection(context, dream, hasAnalysis),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodBanner(BuildContext context, Dream dream) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(dream.mood.icon, color: Colors.white, size: 26),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                dream.mood.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            dream.title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _entryRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor ?? AppColors.primary),
        const SizedBox(width: AppConstants.spacingL),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, letterSpacing: 1.1),
              ),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tagsSection(BuildContext context, Dream dream) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.sell_outlined, size: 20, color: AppColors.primary),
        const SizedBox(width: AppConstants.spacingL),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.tagsLabel.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, letterSpacing: 1.1),
              ),
              const SizedBox(height: AppConstants.spacingS),
              Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingS,
                children: [
                  for (final tag in dream.tags) DreamTagChip(label: tag),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: AppColors.textMuted,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildAnalysisSection(
    BuildContext context,
    Dream dream,
    bool hasAnalysis,
  ) {
    final analysisController = DreamScope.analysisOf(context);
    final existing = analysisController.analysisForDream(dream.id);

    final title = hasAnalysis
        ? AppStrings.analysisAvailableTitle
        : AppStrings.analyzeDream;
    final body = hasAnalysis
        ? AppStrings.analysisAvailableBody
        : AppStrings.analyzeDreamBody;
    final buttonLabel = hasAnalysis
        ? AppStrings.viewAnalysis
        : AppStrings.analyzeDream;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                AppStrings.dreamAnalysisTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const Divider(height: 24),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          AppButton(
            label: buttonLabel,
            icon: Icons.auto_awesome,
            onPressed: () {
              Navigator.of(context).push(
                fadePageRoute(
                  DreamAnalysisScreen(dream: dream, existingAnalysis: existing),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.dream});

  final Dream dream;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'More options',
      onSelected: (value) {
        if (value == 'edit') {
          _edit(context);
        } else if (value == 'delete') {
          _confirmDelete(context);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text(AppStrings.edit)),
        PopupMenuItem(value: 'delete', child: Text(AppStrings.delete)),
      ],
    );
  }

  void _edit(BuildContext context) {
    Navigator.of(context).push(fadePageRoute(EditDreamScreen(dream: dream)));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteTitle),
        content: const Text(AppStrings.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final controller = DreamScope.of(context);
    try {
      await controller.deleteDream(dream.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.saveError)));
      return;
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.dreamDeleted)));
    Navigator.of(context).pop();
  }
}
