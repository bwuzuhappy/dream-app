import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';

/// Profile tab: personal details, summary and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final dream = controller.dream;

    final name =
        (profile?.firstName.isNotEmpty ?? false) ? profile!.firstName : 'Dreamer';
    final initials = name.isEmpty
        ? '?'
        : name.characters.first.toUpperCase();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            AppStrings.profileTitle,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppCard(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.heroGradient,
                      ),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingL),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile?.country ?? AppStrings.notSet,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXL),
                _DetailRow(
                  icon: Icons.cake_outlined,
                  label: AppStrings.ageLabel,
                  value: profile?.age?.toString() ?? AppStrings.notSet,
                ),
                const SizedBox(height: AppConstants.spacingM),
                _DetailRow(
                  icon: Icons.school_outlined,
                  label: AppStrings.educationLevelLabel,
                  value: profile?.educationLevel?.label ?? AppStrings.notSet,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          _ProfileMenuTile(
            icon: Icons.flag_outlined,
            title: AppStrings.myDreamEntry,
            trailing: dream?.title ?? AppStrings.notSet,
            onTap: () => onOpenTab(1),
          ),
          _ProfileMenuTile(
            icon: Icons.trending_up_outlined,
            title: AppStrings.myProgress,
            trailing: controller.hasRoadmap
                ? '${controller.completedSteps}/${controller.totalSteps}'
                : AppStrings.notSet,
            onTap: () => onOpenTab(3),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          Text(
            AppStrings.settings,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.spacingM),
          const _ProfileMenuTile(
            icon: Icons.shield_outlined,
            title: AppStrings.privacy,
            trailing: AppStrings.comingSoon,
          ),
          const _ProfileMenuTile(
            icon: Icons.info_outline,
            title: AppStrings.about,
            trailing: AppStrings.comingSoon,
          ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppConstants.spacingM),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingM,
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
              ),
              if (trailing != null)
                Flexible(
                  child: Text(
                    trailing!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(width: AppConstants.spacingS),
              Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}