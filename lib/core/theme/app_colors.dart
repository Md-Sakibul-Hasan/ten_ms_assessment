import 'package:flutter/material.dart';

/// Core brand palette for Notice 101.
///
/// Hex values come from the assessment design direction so every screen
/// pulls colour from a single source of truth.
abstract final class AppColors {
  static const Color primary = Color(0xFF0891B2);
  static const Color primaryStrong = Color(0xFF0E7490);
  static const Color primaryOnDark = Color(0xFF22B8D6);
  static const Color primarySoft = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color inkMuted = Color(0xFF4A6572);
  static const Color inkMutedOnDark = Color(0xFF9FB6C0);
  static const Color danger = Color(0xFFE5484D);
  static const Color retryAction = Color(0xFFF59E0B);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color canvasLight = primarySoft;
  static const Color surfaceDark = ink;
  static const Color canvasDark = Color(0xFF08171E);

  static const Color outlineLight = Color(0xFFC7DEE6);
  static const Color outlineDark = Color(0xFF243F4B);
}
