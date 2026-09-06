import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_button.dart';
import '../../models/skill.dart';
import '../../models/skill_progress.dart';
import 'widgets/skill_status_chip.dart';

/// Detail view for a single skill: its journey, status and progress.
class SkillDetailScreen extends StatefulWidget {
  const SkillDetailScreen({super.key, required this.skillId});

  final String skillId;

  @override
  State<SkillDetailScreen> createState() => _SkillDetailScreenState();
}

class _SkillDetailScreenState extends State<SkillDetailScreen> {
  int _progress = 0;
  SkillStatus _status = SkillStatus.notStarted;
  bool _initialized = false;

  Skill? _findSkill(AppController controller) {
    for (final s in controller.skills) {
      if (s.id == widget.skillId) return s;
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final skill = _findSkill(AppScope.of(context));
      if (skill != null) {
        _progress = skill.progressPercent.round();
        _status = skill.status;
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final skill = _findSkill(controller);
    if (skill == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.mySkillsTitle)),
        body: const Center(child: Text('Skill not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(skill.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Row(
            children: [
              Expanded(
                child: Text(
                  skill.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SkillStatusChip(status: skill.status),
            ],
          ),
          if (skill.category != null) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              skill.category!.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.skillJourneyTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.spacingM),
                Text(
                  '$_progress%',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppConstants.spacingL),
                Slider(
                  value: _progress.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: '$_progress%',
                  onChanged: (value) =>
                      setState(() => _progress = value.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.skillStatusToUpdate,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.spacingM),
                _StatusSelector(
                  selected: _status,
                  onSelected: (s) => setState(() => _status = s),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.selfAssessedNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppButton(
            label: AppStrings.save,
            icon: Icons.check,
            onPressed: () async {
              await controller.setSkillProgress(
                skillId: skill.id,
                skillName: skill.name,
                progress: _progress,
              );
              await controller.setSkillStatus(
                skillId: skill.id,
                skillName: skill.name,
                status: _status,
              );
              if (context.mounted) Navigator.of(context).maybePop();
            },
          ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({required this.selected, required this.onSelected});

  final SkillStatus selected;
  final ValueChanged<SkillStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    // Show a label + selector for each supported status.
    return Wrap(
      spacing: AppConstants.spacingS,
      runSpacing: AppConstants.spacingS,
      children: [
        for (final status in SkillStatus.values)
          ChoiceChip(
            label: Text(status.label),
            selected: selected == status,
            onSelected: (_) => onSelected(status),
          ),
      ],
    );
  }
}
