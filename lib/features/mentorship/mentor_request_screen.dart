import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/mentor.dart';

/// Screen for writing and sending a mentorship request to a mentor.
///
/// Sending a request never implies acceptance — the mentor must respond.
class MentorRequestScreen extends StatefulWidget {
  const MentorRequestScreen({super.key, required this.mentor});

  final Mentor mentor;

  @override
  State<MentorRequestScreen> createState() => _MentorRequestScreenState();
}

class _MentorRequestScreenState extends State<MentorRequestScreen> {
  final _controller = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(AppController app) async {
    final text = _controller.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    final request = await app.sendMentorshipRequest(
      mentor: widget.mentor,
      message: text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (request != null) {
        _sent = true;
      } else {
        _error =
            text.length > app.maxRequestMessageLength
                ? AppStrings.requestMessageTooLong
                : AppStrings.requestAlreadyPending;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final maxLength = app.maxRequestMessageLength;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestMentorship)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request to ${widget.mentor.displayName}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.mentor.field != null) ...[
                  const SizedBox(height: AppConstants.spacingXS),
                  Text(
                    widget.mentor.field!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.requestIntro,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          TextField(
            controller: _controller,
            enabled: !_sent,
            maxLines: 4,
            maxLength: maxLength,
            decoration: const InputDecoration(
              labelText: AppStrings.requestMessage,
              hintText: AppStrings.requestMessageHint,
              alignLabelWithHint: true,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingL),
          if (_sent)
            AppCard(
              color: AppColors.success.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: Text(
                      AppStrings.requestSent,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            AppButton(
              label: AppStrings.requestMentorship,
              icon: Icons.send,
              loading: _busy,
              onPressed: () => _send(app),
            ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            AppStrings.mentoringMessagingNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }
}
