import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/dream_scope.dart';
import '../../core/widgets/stat_card.dart';

/// The user profile screen showing their dream journey and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DreamScope.of(context);
    final analysisController = DreamScope.analysisOf(context);
    final recorded = controller.totalDreams;
    final streak = controller.currentStreak;
    final analyzed = analysisController.analyzedCount;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.dreamJourney,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingL),
            Wrap(
              spacing: AppConstants.spacingM,
              runSpacing: AppConstants.spacingM,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width >= 600
                      ? 200
                      : (MediaQuery.of(context).size.width -
                                (AppConstants.screenPaddingH * 2) -
                                AppConstants.spacingM) /
                            2,
                  child: StatCard(
                    value: '$recorded',
                    label: AppStrings.dreamsRecorded,
                    icon: Icons.menu_book_outlined,
                    accentColor: AppColors.primary,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width >= 600
                      ? 200
                      : (MediaQuery.of(context).size.width -
                                (AppConstants.screenPaddingH * 2) -
                                AppConstants.spacingM) /
                            2,
                  child: StatCard(
                    value: '$analyzed',
                    label: AppStrings.dreamsAnalyzed,
                    icon: Icons.auto_awesome,
                    accentColor: AppColors.accentBlue,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width >= 600
                      ? 200
                      : MediaQuery.of(context).size.width -
                            (AppConstants.screenPaddingH * 2),
                  child: StatCard(
                    value: '$streak',
                    label: AppStrings.currentStreak,
                    icon: Icons.local_fire_department_outlined,
                    accentColor: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXXL),
            Text('Settings', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppConstants.spacingL),
            _buildSettingsList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            gradient: AppColors.heroGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 36),
        ),
        const SizedBox(width: AppConstants.spacingL),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.defaultUserName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.tagline,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    final items = <_SettingsItem>[
      _SettingsItem(
        icon: Icons.notifications_outlined,
        label: AppStrings.notifications,
      ),
      _SettingsItem(icon: Icons.palette_outlined, label: AppStrings.appearance),
      _SettingsItem(icon: Icons.lock_outline, label: AppStrings.privacy),
      _SettingsItem(icon: Icons.info_outline, label: AppStrings.about),
    ];

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 56,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            _SettingsRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _SettingsItem {
  const _SettingsItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.item});

  final _SettingsItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon, color: AppColors.primary),
      title: Text(item.label),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.label} is coming soon.')),
        );
      },
    );
  }
}
