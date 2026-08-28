import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dream_scope.dart';
import '../../models/dream.dart';
import '../../models/dream_analysis.dart';
import 'widgets/analysis_header.dart';
import 'widgets/emotion_card.dart';
import 'widgets/interpretation_card.dart';
import 'widgets/reflection_card.dart';
import 'widgets/symbol_card.dart';
import 'widgets/theme_chip.dart';

/// The premium, scrollable screen showing a completed dream analysis.
///
/// Renders each section as a card and gracefully omits any that are empty.
class AnalysisResultScreen extends StatefulWidget {
  const AnalysisResultScreen({
    super.key,
    required this.dream,
    required this.analysis,
    this.isSaved = false,
    this.showDemoNotice = false,
  });

  final Dream dream;
  final DreamAnalysis analysis;
  final bool isSaved;
  final bool showDemoNotice;

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  bool _saving = false;

  bool get _isSaved => widget.isSaved;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await DreamScope.analysisOf(context).save(widget.analysis);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.analysisSaved)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.saveError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.analysis;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.dreamAnalysisTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.screenPaddingH,
            AppConstants.spacingS,
            AppConstants.screenPaddingH,
            AppConstants.spacingXL,
          ),
          children: [
            AnalysisHeader(
              dream: widget.dream,
              summary: analysis.summary,
              showDemoNotice: widget.showDemoNotice,
            ),
            const SizedBox(height: AppConstants.spacingXXL),
            _sectionHeader(context, AppStrings.overallInterpretation),
            const SizedBox(height: AppConstants.spacingM),
            InterpretationCard(text: analysis.interpretation),

            if (analysis.emotions.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXXL),
              _sectionHeader(context, AppStrings.emotionalLandscape),
              const SizedBox(height: AppConstants.spacingM),
              for (final emotion in analysis.emotions) ...[
                EmotionCard(emotion: emotion),
                const SizedBox(height: AppConstants.spacingM),
              ],
            ],

            ...[
              const SizedBox(height: AppConstants.spacingXXL),
              _sectionHeader(context, AppStrings.dreamSymbols),
              const SizedBox(height: AppConstants.spacingM),
              if (analysis.symbols.isEmpty)
                _inlineEmpty(context, AppStrings.noSymbolsFound)
              else
                for (final symbol in analysis.symbols) ...[
                  SymbolCard(symbol: symbol),
                  const SizedBox(height: AppConstants.spacingM),
                ],
            ],

            if (analysis.themes.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXXL),
              _sectionHeader(context, AppStrings.possibleThemes),
              const SizedBox(height: AppConstants.spacingM),
              Wrap(
                spacing: AppConstants.spacingM,
                runSpacing: AppConstants.spacingM,
                children: [
                  for (final theme in analysis.themes) ThemeChip(label: theme),
                ],
              ),
            ],

            if (analysis.possibleMeanings.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXXL),
              _sectionHeader(context, AppStrings.possibleMeanings),
              const SizedBox(height: AppConstants.spacingM),
              for (final meaning in analysis.possibleMeanings)
                _MeaningCard(text: meaning),
            ],

            if (analysis.reflectionQuestions.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXXL),
              _sectionHeader(context, AppStrings.questionsToReflectOn),
              const SizedBox(height: AppConstants.spacingM),
              for (final question in analysis.reflectionQuestions) ...[
                ReflectionCard(text: question),
                const SizedBox(height: AppConstants.spacingM),
              ],
            ],

            const SizedBox(height: AppConstants.spacingXXL),
            _disclaimer(context),

            const SizedBox(height: AppConstants.spacingXL),
            if (!_isSaved)
              AppButton(
                label: AppStrings.saveAnalysis,
                icon: Icons.bookmark_add_outlined,
                loading: _saving,
                onPressed: _saving ? null : _save,
              )
            else
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppStrings.analysisSaved,
                      style: const TextStyle(color: AppColors.success),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppConstants.spacingS),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _inlineEmpty(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _disclaimer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.textMuted),
          const SizedBox(width: AppConstants.spacingS),
          Expanded(
            child: Text(
              AppStrings.analysisDisclaimer,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeaningCard extends StatelessWidget {
  const _MeaningCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    // Support a "Heading\n\nbody" shape produced by the mock provider.
    final parts = text.split('\n\n');
    final heading = parts.isNotEmpty ? parts.first : '';
    final body = parts.length > 1 ? parts.sublist(1).join('\n\n') : null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading.isNotEmpty)
            Text(heading, style: Theme.of(context).textTheme.titleMedium),
          if (body != null && body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
