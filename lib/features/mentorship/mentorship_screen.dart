import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../models/mentor.dart';
import '../../models/mentor_match.dart';
import 'mentor_detail_screen.dart';
import 'widgets/mentor_match_card.dart';

/// The mentorship discovery screen: recommended mentors, search and filtering.
class MentorshipScreen extends StatefulWidget {
  const MentorshipScreen({super.key, this.initialField});

  final String? initialField;

  @override
  State<MentorshipScreen> createState() => _MentorshipScreenState();
}

class _MentorshipScreenState extends State<MentorshipScreen> {
  String _query = '';
  String? _field;
  bool _verifiedOnly = false;

  @override
  void initState() {
    super.initState();
    _field = widget.initialField;
  }

  List<MentorMatch> _results(AppController controller) {
    var list = controller.searchMentors(_query);
    if (_field != null && _field!.isNotEmpty && _field != AppStrings.allFields) {
      list = list
          .where((m) => (m.mentor.field ?? '') == _field)
          .toList();
    }
    if (_verifiedOnly) {
      list = list.where((m) => m.mentor.isVerified).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final all = controller.allMentors;
    final results = _results(controller);
    final fields = controller.mentorFields;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.mentorshipTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPaddingH,
              AppConstants.spacingS,
              AppConstants.screenPaddingH,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.mentorshipSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingM),
                TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.searchMentors,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: 'Clear search',
                            onPressed: () => setState(() => _query = ''),
                          ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppConstants.spacingM),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text(AppStrings.allFields),
                        selected: _field == null,
                        onSelected: (_) => setState(() => _field = null),
                      ),
                      for (final f in fields) ...[
                        const SizedBox(width: AppConstants.spacingS),
                        ChoiceChip(
                          label: Text(f),
                          selected: _field == f,
                          onSelected: (_) => setState(() => _field = f),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingM),
                Row(
                  children: [
                    const Icon(Icons.verified, size: 16, color: AppColors.success),
                    const SizedBox(width: AppConstants.spacingS),
                    const Expanded(
                      child: Text(AppStrings.verifiedMentor),
                    ),
                    Switch(
                      value: _verifiedOnly,
                      onChanged: (v) => setState(() => _verifiedOnly = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: all.isEmpty
                ? const _ErrorState()
                : results.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(
                          height: AppConstants.spacingL,
                        ),
                        itemBuilder: (context, index) {
                          final match = results[index];
                          return Semantics(
                            button: true,
                            label:
                                '${match.mentor.displayName}, ${match.strength.label}',
                            child: MentorMatchCard(
                              match: match,
                              onTap: () => _openMentor(controller, match.mentor),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _openMentor(AppController controller, Mentor mentor) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MentorDetailScreen(mentorId: mentor.id),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              AppStrings.noMentorsMatchTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              AppStrings.noMentorsMatchBody,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              "We couldn't load mentors.",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppConstants.spacingM),
            FilledButton.icon(
              onPressed: () => AppScope.of(context).load(),
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
