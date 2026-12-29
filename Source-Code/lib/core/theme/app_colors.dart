import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand colors
  static const Color primary = Color(0xFFE65100); // Safety Orange
  static const Color primaryLight = Color(0xFFFF833A);
  static const Color primaryDark = Color(0xFFAC1900);

  static const Color secondary = Color(0xFF1E3A5F); // Steel Blue
  static const Color secondaryLight = Color(0xFF4B648D);
  static const Color secondaryDark = Color(0xFF001535);

  // Light surface & text
  static const Color lightBackground = Color(0xFFF5F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF1F5);
  static const Color lightBorder = Color(0xFFDDE2E9);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);

  // Dark surface & text
  static const Color darkBackground = Color(0xFF0F1419);
  static const Color darkSurface = Color(0xFF1A212B);
  static const Color darkSurfaceVariant = Color(0xFF242E3B);
  static const Color darkBorder = Color(0xFF313D4D);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  // Semantic status colors
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);
}
