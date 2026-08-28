import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/dream_scope.dart';
import '../../core/widgets/stat_card.dart';

/// A personal analytics dashboard summarizing the user's dream journal.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DreamScope.of(context);
    final analysisController = DreamScope.analysisOf(context);
    final total = controller.totalDreams;
    final thisWeek = controller.dreamsThisWeek;
    final commonMood = controller.mostCommonMood;
    final streak = controller.currentStreak;
    final recurringSymbols = analysisController.recurringSymbols;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.insightsTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            Text(
              AppStrings.insightsSubtitle,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            if (total == 0)
              const _NotEnoughData()
            else ...[
              if (total < 2)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppConstants.spacingM),
                  child: _NotEnoughData(compact: true),
                ),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '$total',
                      label: AppStrings.totalDreams,
                      icon: Icons.menu_book_outlined,
                      accentColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: StatCard(
                      value: '$thisWeek',
                      label: AppStrings.dreamsThisWeek,
                      icon: Icons.calendar_today_outlined,
                      accentColor: AppColors.accentBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingM),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: commonMood?.label ?? '—',
                      label: AppStrings.mostCommonMood,
                      icon: commonMood?.icon ?? Icons.mood,
                      accentColor: commonMood?.color ?? AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: StatCard(
                      value: '$streak',
                      label: AppStrings.currentStreak,
                      icon: Icons.local_fire_department_outlined,
                      accentColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.spacingXL),
            if (recurringSymbols.isNotEmpty)
              _recurringSymbolsSection(context, recurringSymbols)
            else
              _placeholderInsight(
                context,
                icon: Icons.sell_outlined,
                title: AppStrings.recurringSymbols,
                subtitle: 'Themes that appear across your dreams',
              ),
            const SizedBox(height: AppConstants.spacingM),
            _placeholderInsight(
              context,
              icon: Icons.timeline,
              title: AppStrings.dreamPatterns,
              subtitle: 'Trends in your dream frequency and moods',
            ),
          ],
        ),
      ),
    );
  }

  Widget _recurringSymbolsSection(
    BuildContext context,
    Map<String, int> recurringSymbols,
  ) {
    final sorted = recurringSymbols.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.cardPadding),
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
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(
                  Icons.sell_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.recurringSymbols,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Symbols that repeat across your analyzed dreams',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              for (final entry in sorted)
                _symbolCountChip(context, entry.key, entry.value),
            ],
          ),
        ],
      ),
    );
  }

  Widget _symbolCountChip(BuildContext context, String name, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 13, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            name,
            style: const TextStyle(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '×$count',
            style: const TextStyle(
              color: AppColors.primarySoft,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderInsight(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Text(
            AppStrings.comingSoon,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NotEnoughData extends StatelessWidget {
  const _NotEnoughData({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: compact ? 0 : AppConstants.spacingXL),
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          const Icon(Icons.query_stats, color: AppColors.textMuted, size: 36),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.notEnoughData,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            compact ? 'Record a few more dreams to unlock your insights.' : 'Record your dreams and your personalized insights will appear here.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
