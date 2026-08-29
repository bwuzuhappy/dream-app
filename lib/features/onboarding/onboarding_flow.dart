import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/app_scope.dart';
import 'onboarding_complete_screen.dart';
import 'profile_setup_screen.dart';
import 'welcome_screen.dart';
import 'dream_setup_screen.dart';

/// The 4-screen onboarding experience:
/// Welcome → Profile setup → Dream setup → Completed.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _page = 0;

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: AppConstants.pageTransitionDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _next() => _goTo(_page + 1);

  void _onPageChanged(int index) => setState(() => _page = index);

  Future<void> _buildPath() async {
    // Complete onboarding; the root will swap to the main app automatically.
    final controller = AppScope.of(context);
    await controller.completeOnboarding();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          WelcomeScreen(
            onStart: _next,
            onHaveAccount: _showSignInSoon,
          ),
          ProfileSetupScreen(onNext: _next),
          DreamSetupScreen(onComplete: _next),
          OnboardingCompleteScreen(onBuildPath: _buildPath),
        ],
      ),
      bottomNavigationBar: _page == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.screenPaddingH),
                child: Text(
                  'Step $_page of 3',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
    );
  }

  void _showSignInSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sign in is coming soon.')),
    );
  }
}
