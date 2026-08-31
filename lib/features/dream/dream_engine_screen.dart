import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../roadmap/roadmap_screen.dart';

/// The post-dream-creation screen: invites the user to build their path, plays
/// a short loading animation, then reveals the generated roadmap.
class DreamEngineScreen extends StatefulWidget {
  const DreamEngineScreen({super.key});

  @override
  State<DreamEngineScreen> createState() => _DreamEngineScreenState();
}

enum _EnginePhase { intro, generating, done }

class _DreamEngineScreenState extends State<DreamEngineScreen> {
  _EnginePhase _phase = _EnginePhase.intro;
  int _messageIndex = 0;
  bool _building = false;

  static const _messages = [
    AppStrings.loadingUnderstand,
    AppStrings.loadingFindSteps,
    AppStrings.loadingBuildPath,
  ];

  Timer? _messageTimer;

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  Future<void> _build() async {
    setState(() {
      _building = true;
      _phase = _EnginePhase.generating;
    });
    _startMessageCycle();

    final controller = AppScope.of(context);
    await controller.buildRoadmap();

    _messageTimer?.cancel();
    if (!mounted) return;
    setState(() => _phase = _EnginePhase.done);

    // Short pause so the "done" state is perceptible before moving on.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      appPageRoute(RoadmapScreen(welcome: true)),
    );
  }

  void _startMessageCycle() {
    _messageTimer?.cancel();
    _messageIndex = 0;
    _messageTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted) return;
      setState(() {
        _messageIndex = (_messageIndex + 1) % _messages.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final dream = controller.dream;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        shape: BoxShape.circle,
                      ),
                      child: _phase == _EnginePhase.intro
                          ? const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 44,
                            )
                          : const Padding(
                              padding: EdgeInsets.all(26),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXXL),
                  if (_phase == _EnginePhase.intro) ...[
                    Text(
                      dream?.title != null
                          ? 'Your dream:\n${dream!.title}'
                          : AppStrings.letsBuildYourPath,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingL),
                    Text(
                      AppStrings.letsBuildBody,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingXL),
                    AppButton(
                      label: AppStrings.buildMyPath,
                      icon: Icons.rocket_launch,
                      loading: _building,
                      onPressed: _build,
                    ),
                  ] else ...[
                    Text(
                      AppStrings.yourDreamPath,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingL),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Text(
                        _messages[_messageIndex],
                        key: ValueKey(_messageIndex),
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.primarySoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppConstants.spacingXXL),
                  if (_phase != _EnginePhase.intro)
                    Center(
                      child: Text(
                        AppStrings.possiblePathwayNote,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
