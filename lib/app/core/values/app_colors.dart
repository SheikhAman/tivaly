import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary & Secondary Brand Colors (Midnight Royal: Disney+ x HBO Max)
  static const Color primary = Color(0xFF6366F1); // Electric Indigo
  static const Color primaryVariant = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF8B5CF6); // Royal Violet
  static const Color primaryDark = Color(0xFF3730A3);

  static const Color secondary = Color(0xFF22D3EE); // Electric Cyan
  static const Color secondaryVariant = Color(0xFF06B6D4);

  // Midnight Glass Palette (60% Deep Navy Canvas + 30% Elevated Surfaces)
  static const Color obsidianBackground = Color(0xFF070B19); // 60% Midnight Navy
  static const Color obsidianSurface = Color(0xFF0E1428); // 30% Nav / Rail
  static const Color obsidianCard = Color(0xFF151D38); // 30% Cards / Chips
  static const Color obsidianElevated = Color(0xFF1E294B);
  static const Color glassBorder = Color(0x24FFFFFF); // 14% crisp white border
  static const Color glassBorderHighlight = Color(0x558B5CF6);
  static const Color glassFill = Color(0xD9111830); // Translucent surface fill
  static const Color glassFillDark =
      Color(0xCC070B19); // Translucent backdrop fill
  static const Color liveIndicator =
      Color(0xFF1CE783); // Hulu-style vivid emerald for Live TV

  // Background & Surface - Light
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Colors.white;
  static const Color cardLight = Colors.white;
  static const Color scaffoldLight = Color(0xFFF4F6F9);

  // Background & Surface - Dark
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF242424);
  static const Color scaffoldDark = Color(0xFF121212);

  // Text Colors
  static const Color textPrimaryLight = Color(0xFF1F2937);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textMutedLight = Color(0xFF9CA3AF);

  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFFD1D5DB);
  static const Color textMutedDark = Color(0xFF9CA3AF);

  // Borders & Dividers
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF374151);
  static const Color dividerLight = Color(0xFFF3F4F6);
  static const Color dividerDark = Color(0xFF1F2937);

  // Status & Feedback Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Neutral Grays
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // Shimmer
  static const Color shimmerBaseLight = Color(0xFFE0E0E0);
  static const Color shimmerHighlightLight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF2C2C2C);
  static const Color shimmerHighlightDark = Color(0xFF3D3D3D);

  // Palette Seeds for dynamic theming
  static const List<Color> seeds = [
    Color(0xFFE52041), // Cinema Crimson (Tivaly Default)
    Color(0xFF6366F1), // Electric Indigo
    Color(0xFF06B6D4), // Cyber Cyan
    Color(0xFF10B981), // Emerald Stream
    Color(0xFFF59E0B), // Amber Glow
    Color(0xFF8B5CF6), // Royal Violet
  ];

  static Color seedAt(int index) {
    if (index < 0 || index >= seeds.length) {
      return seeds[0];
    }
    return seeds[index];
  }
}
