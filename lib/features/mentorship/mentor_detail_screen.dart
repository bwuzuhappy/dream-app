import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../models/mentor.dart';
import '../../models/mentor_match.dart';
import 'mentor_request_screen.dart';
import 'widgets/mentor_card.dart';
import 'widgets/mentorship_status_chip.dart';

/// Full professional profile of a mentor, with request/save/block/report actions.
///
/// Only professional information is shown. Private contact details are never
/// exposed.
class MentorDetailScreen extends StatelessWidget {
  const MentorDetailScreen({super.key, required this.mentorId});

  final String mentorId;

  Future<void> _openRequest(BuildContext context, AppController app, Mentor mentor) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MentorRequestScreen(mentor: mentor),
      ),
    );
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mentor = app.mentorById(mentorId);
    if (mentor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.mentorshipTitle)),
        body: const Center(child: Text('Mentor not found.')),
      );
    }

    final match = app.matchForMentor(mentorId);
    final isSaved = app.isMentorSaved(mentorId);
    final isBlocked = app.isMentorBlocked(mentorId);
    final pending = app.pendingRequestForMentor(mentorId);

    return Scaffold(
      appBar: AppBar(title: Text(mentor.displayName)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          MentorCard(mentor: mentor),
          const SizedBox(height: AppConstants.spacingM),
          if (match != null && match.reasons.isNotEmpty)
            _WhyThisMentor(match: match),
          if (mentor.bio != null && mentor.bio!.trim().isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingL),
            _Section(
              title: AppStrings.aboutMe,
              child: Text(
                mentor.bio!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          if (mentor.experienceSummary != null &&
              mentor.experienceSummary!.trim().isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingL),
            _Section(
              title: AppStrings.mentoring,
              child: Text(
                mentor.experienceSummary!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          if (mentor.education.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingL),
            _Section(title: AppStrings.myEducation, child: _BulletList(mentor.education)),
          ],
          if (mentor.organization != null) ...[
            const SizedBox(height: AppConstants.spacingL),
            _MetaRow(icon: Icons.business_outlined, text: mentor.organization!),
          ],
          const SizedBox(height: AppConstants.spacingL),
          _MetaRow(
            icon: Icons.public,
            text: mentor.country != null && mentor.country!.trim().isNotEmpty
                ? mentor.country!
                : 'Location not specified',
          ),
          if (mentor.languages.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingL),
            _MetaRow(icon: Icons.translate, text: mentor.languages.join(', ')),
          ],
          const SizedBox(height: AppConstants.spacingL),
          const _MessagingPlaceholder(),
          const SizedBox(height: AppConstants.spacingXL),

          if (isBlocked) ...[
            AppButton(
              label: AppStrings.unblock,
              type: AppButtonType.secondary,
              icon: Icons.lock_open,
              onPressed: () async => app.unblockMentor(mentorId),
            ),
          ] else if (pending != null) ...[
            AppCard(
              color: AppColors.warning.withValues(alpha: 0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          AppStrings.requestAlreadyPending,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      MentorshipStatusChip(status: pending.status),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    pending.message ?? AppStrings.mentoringMessagingNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            AppButton(
              label: AppStrings.requestMentorship,
              icon: Icons.send,
              onPressed: () => _openRequest(context, app, mentor),
            ),
          ],
          const SizedBox(height: AppConstants.spacingM),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: isSaved ? AppStrings.savedMentor : AppStrings.saveMentor,
                  icon: isSaved ? Icons.star : Icons.star_border,
                  type: AppButtonType.secondary,
                  onPressed: () async => app.toggleSaveMentor(mentorId),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmAction(
                    context,
                    title: AppStrings.reportMentorTitle,
                    body: AppStrings.reportMentorBody,
                    confirmLabel: AppStrings.reportMentor,
                    onConfirm: () => app.reportMentor(mentorId: mentorId, reason: ''),
                  ),
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text(AppStrings.reportMentor),
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmAction(
                    context,
                    title: AppStrings.blockMentorTitle,
                    body: AppStrings.blockMentorBody,
                    confirmLabel: AppStrings.blockMentor,
                    onConfirm: () => app.blockMentor(mentorId),
                  ),
                  icon: const Icon(Icons.block_outlined),
                  label: const Text(AppStrings.blockMentor),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }
}

class _WhyThisMentor extends StatelessWidget {
  const _WhyThisMentor({required this.match});

  final MentorMatch match;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.primarySoft),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                AppStrings.reasonTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              _StrengthTag(match: match),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          for (final reason in match.reasons) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check, size: 16, color: AppColors.success),
                const SizedBox(width: AppConstants.spacingS),
                Expanded(
                  child: Text(
                    reason,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXS),
          ],
        ],
      ),
    );
  }
}

class _StrengthTag extends StatelessWidget {
  const _StrengthTag({required this.match});

  final MentorMatch match;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLighter,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        match.strength.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.primarySoft,
          fontWeight: FontWeight.w700,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: AppConstants.spacingM),
        child,
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.circle, size: 6, color: AppColors.textMuted),
              const SizedBox(width: AppConstants.spacingS),
              Expanded(
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXS),
        ],
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MessagingPlaceholder extends StatelessWidget {
  const _MessagingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.surfaceLighter,
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline, color: AppColors.textMuted),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Text(
              AppStrings.mentoringMessagingNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
