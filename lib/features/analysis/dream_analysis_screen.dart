import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dream_scope.dart';
import '../../models/dream.dart';
import '../../models/dream_analysis.dart';
import 'analysis_loading_screen.dart';
import 'analysis_result_screen.dart';

/// Orchestrates a single dream-analysis flow.
///
/// When opened for a fresh analysis it runs the (async) AI provider, shows the
/// loading experience, then displays the result (with optional save). When it
/// already has a saved analysis it shows the result immediately. Failures are
/// handled gracefully with a "Try Again" action and never lose the original
/// dream.
class DreamAnalysisScreen extends StatefulWidget {
  const DreamAnalysisScreen({
    super.key,
    required this.dream,
    this.existingAnalysis,
  });

  final Dream dream;

  /// A previously-saved analysis to view directly, if any.
  final DreamAnalysis? existingAnalysis;

  @override
  State<DreamAnalysisScreen> createState() => _DreamAnalysisScreenState();
}

enum _Phase { loading, result, error }

class _DreamAnalysisScreenState extends State<DreamAnalysisScreen> {
  _Phase _phase = _Phase.loading;
  DreamAnalysis? _result;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _start();
    }
  }

  Future<void> _start() async {
    final existing = widget.existingAnalysis;
    if (existing != null) {
      setState(() {
        _result = existing;
        _phase = _Phase.result;
      });
      return;
    }

    setState(() => _phase = _Phase.loading);
    try {
      final controller = DreamScope.analysisOf(context);
      final analysis = await controller.generate(widget.dream);
      if (!mounted) return;
      setState(() {
        _result = analysis;
        _phase = _Phase.result;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
      });
    }
  }

  void _retry() {
    setState(() => _phase = _Phase.loading);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _Phase.loading => const AnalysisLoadingScreen(),
      _Phase.result => AnalysisResultScreen(
        dream: widget.dream,
        analysis: _result!,
        isSaved: widget.existingAnalysis != null,
        showDemoNotice: widget.existingAnalysis == null,
      ),
      _Phase.error => _ErrorView(onRetry: _retry),
    };
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingXL,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                Text(
                  AppStrings.analysisFailedTitle,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  AppStrings.analysisFailedBody,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary, height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingXL),
                AppButton(
                  label: AppStrings.tryAgain,
                  icon: Icons.refresh,
                  onPressed: onRetry,
                  expand: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
