import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Builds a [PageRoute] with a subtle fade + slide transition used across the
/// app for gentle motion.
PageRoute<T> appPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: AppConstants.pageTransitionDuration,
    reverseTransitionDuration: AppConstants.pageTransitionDuration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
