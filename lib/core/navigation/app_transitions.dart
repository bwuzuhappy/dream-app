import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Builds a [PageRoute] with a subtle fade transition used across the app.
PageRoute<T> fadePageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: AppConstants.pageTransitionDuration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      );
    },
  );
}
