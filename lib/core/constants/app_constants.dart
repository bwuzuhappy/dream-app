import 'package:flutter/material.dart';

/// Centralized spacing, radius and layout constants.
class AppConstants {
  AppConstants._();

  // Spacing
  static const double spacingXS = 4;
  static const double spacingS = 8;
  static const double spacingM = 12;
  static const double spacingL = 16;
  static const double spacingXL = 24;
  static const double spacingXXL = 32;

  // Radius
  static const double radiusS = 12;
  static const double radiusM = 16;
  static const double radiusL = 20;
  static const double radiusXL = 24;

  // Layout
  static const double screenPaddingH = 20;
  static const double cardPadding = 18;

  // Misc
  static const String defaultUserName = 'Dreamer';
  static const Duration pageTransitionDuration = Duration(milliseconds: 280);
  static const Offset navBarShadowOffset = Offset(0, -4);
}
