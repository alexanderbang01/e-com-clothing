import 'package:flutter/material.dart';

abstract final class AppColors {
  // Light mode
  static const backgroundLight = Color(0xFFFAFAF9);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const cardLight = Color(0xFFF4F4F2);
  static const textPrimaryLight = Color(0xFF111110);
  static const textSecondaryLight = Color(0xFF6C6C6A);
  static const textTertiaryLight = Color(0xFFA8A8A5);
  static const accentLight = Color(0xFF111110);
  static const borderLight = Color(0xFFE5E5E3);
  static const dividerLight = Color(0xFFF0F0EE);
  static const overlayLight = Color(0x0A111110);

  // Dark mode
  static const backgroundDark = Color(0xFF0C0C0B);
  static const surfaceDark = Color(0xFF161615);
  static const cardDark = Color(0xFF1E1E1C);
  static const textPrimaryDark = Color(0xFFF4F4F2);
  static const textSecondaryDark = Color(0xFF8A8A88);
  static const textTertiaryDark = Color(0xFF5C5C5A);
  static const accentDark = Color(0xFFF4F4F2);
  static const borderDark = Color(0xFF2A2A28);
  static const dividerDark = Color(0xFF1E1E1C);
  static const overlayDark = Color(0x14F4F4F2);

  // Semantic
  static const success = Color(0xFF2D6A4F);
  static const successLight = Color(0xFFD8F3DC);
  static const error = Color(0xFFC1121F);
  static const errorLight = Color(0xFFFFE8E8);
  static const warning = Color(0xFF9C6600);
  static const warningLight = Color(0xFFFFF3C4);

  // Category accent colors (muted, editorial)
  static const accentSand = Color(0xFFD4C5B2);
  static const accentSlate = Color(0xFFB2BEC3);
  static const accentSage = Color(0xFFB7C9B5);
  static const accentTerra = Color(0xFFD4A99A);
  static const accentOchre = Color(0xFFD4B896);

  static const transparent = Color(0x00000000);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
}
