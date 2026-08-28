import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';

/// A calm, animated loading experience shown while a dream is being analyzed.
///
/// Rotates through gentle exploratory messages. It never claims access to the
/// user's subconscious — just that themes, emotions and symbols are being
/// considered as possibilities.
class AnalysisLoadingScreen extends StatefulWidget {
  const AnalysisLoadingScreen({super.key});

  @override
  State<AnalysisLoadingScreen> createState() => _AnalysisLoadingScreenState();
}

class _AnalysisLoadingScreenState extends State<AnalysisLoadingScreen>
    with SingleTickerProviderStateMixin {
  static const _messages = [
    AppStrings.loadingMsgThemes,
    AppStrings.loadingMsgPatterns,
    AppStrings.loadingMsgSymbols,
    AppStrings.loadingMsgConnect,
    AppStrings.loadingMsgReflection,
  ];

  late final AnimationController _controller;
  int _messageIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _timer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (!mounted) return;
      setState(() {
        _messageIndex = (_messageIndex + 1) % _messages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingXXL,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _pulsingOrb(),
                const SizedBox(height: AppConstants.spacingXXL),
                Text(
                  AppStrings.loadingMain,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacingM),
                SizedBox(
                  height: 48,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    transitionBuilder: (child, animation) =>
                        FadeTransition(opacity: animation, child: child),
                    child: Text(
                      _messages[_messageIndex % _messages.length],
                      key: ValueKey(_messageIndex),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                Text(
                  AppStrings.loadingSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pulsingOrb() {
    return SizedBox(
      width: 96,
      height: 96,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final scale = 0.9 + (_controller.value * 0.25);
          final opacity = 0.55 + (_controller.value * 0.35);
          return Center(
            child: Container(
              width: 76 * scale,
              height: 76 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [AppColors.primarySoft, AppColors.primary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: opacity * 0.5),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.nights_stay_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
          );
        },
      ),
    );
  }
}
