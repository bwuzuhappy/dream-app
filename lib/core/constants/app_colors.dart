import 'package:flutter/material.dart';

/// Centralized color palette for the Dream app.
///
/// All meaningful colors used across the application should be defined here.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF0B0B14);
  static const Color surface = Color(0xFF151522);
  static const Color surfaceLighter = Color(0xFF1D1D2E);

  // Primary / accent
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primarySoft = Color(0xFFA78BFA);
  static const Color secondary = Color(0xFF6D5BD0);
  static const Color accentBlue = Color(0xFF6C9BFF);

  // Text
  static const Color onBackground = Color(0xFFF5F3FF);
  static const Color textSecondary = Color(0xFF9B99A9);
  static const Color textMuted = Color(0xFF6E6C7E);

  // States / misc
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C39A6), Color(0xFF8B5CF6), Color(0xFF6C9BFF)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6D5BD0)],
  );
}
