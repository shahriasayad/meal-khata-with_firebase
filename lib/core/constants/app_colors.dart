import 'package:flutter/material.dart';

/// Kitchen Ledger color tokens & design system constants.
/// Light and dark semantic tokens are exposed to widgets via [KhataColors]
/// (`context.khata`). Static constants here serve [AppTheme] and non-context
/// utilities such as [AppEasyLoading].
class AppColors {
  // Light palette
  static const Color primary = Color(0xFF9A3412);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primarySoftLight = Color(0xFFFDF2EC);
  static const Color secondary = Color(0xFFC2410C);
  static const Color accent = Color(0xFF065F46);
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFFFFBEB);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color mutedLight = Color(0xFFF6EFEA);
  static const Color foregroundLight = Color(0xFF0F172A);
  static const Color mutedForegroundLight = Color(0xFF475569);
  static const Color borderLight = Color(0xFFEEDFD7);
  static const Color dueLight = Color(0xFFB45309);
  static const Color dueBgLight = Color(0xFFFEF3DC);
  static const Color advanceLight = Color(0xFF065F46);
  static const Color advanceBgLight = Color(0xFFE6F4EF);
  static const Color settledBgLight = Color(0xFFF1EAE5);
  static const Color destructiveLight = Color(0xFFDC2626);
  static const Color destructiveInkLight = Color(0xFFB91C1C);
  static const Color destructiveBgLight = Color(0xFFFEE2E2);
  static const Color shadowLight = Color(0x141C1410);

  // Dark palette (warm espresso surfaces, WCAG-verified ink pairs)
  static const Color primaryInkDark = Color(0xFFF59E6C);
  static const Color primarySoftDark = Color(0xFF3F261B);
  static const Color secondaryDark = Color(0xFFFB923C);
  static const Color backgroundDark = Color(0xFF1C1410);
  static const Color cardDark = Color(0xFF2A211C);
  static const Color mutedDark = Color(0xFF382D27);
  static const Color foregroundDark = Color(0xFFFAF6F1);
  static const Color mutedForegroundDark = Color(0xFFD8C7BE);
  static const Color borderDark = Color(0xFF4D3D35);
  static const Color dueDark = Color(0xFFFDBA74);
  static const Color dueBgDark = Color(0xFF3D2914);
  static const Color advanceDark = Color(0xFF6EE7B7);
  static const Color advanceBgDark = Color(0xFF143329);
  static const Color settledBgDark = Color(0xFF382D27);
  static const Color destructiveDark = Color(0xFFB91C1C);
  static const Color destructiveInkDark = Color(0xFFFCA5A5);
  static const Color destructiveBgDark = Color(0xFF3F1A1A);

  AppColors._();
}

/// 4dp base rhythm spacing tokens.
class KhataSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Responsive breakpoint & max column widths.
  static const double wideBreakpoint = 600;
  static const double maxContentWidth = 720;
  static const double maxAuthWidth = 420;
  static const double minTouchTarget = 48;

  KhataSpace._();
}

/// Corner radius tokens.
class KhataRadius {
  static const double control = 10;
  static const double card = 16;
  static const double sheet = 20;
  static const double pill = 999;

  KhataRadius._();
}

/// Motion duration & curve tokens (subtle press & progress only).
class KhataMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 220);
  static const Curve ease = Curves.easeOutCubic;

  KhataMotion._();
}
