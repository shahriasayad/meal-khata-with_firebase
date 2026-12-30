import 'package:flutter/material.dart';

/// Editorial Ink & Purpose-Coded Ledger color tokens and spacing constants.
/// Light and dark semantic tokens are exposed to widgets via [KhataColors]
/// (`context.khata`). Static constants here serve [AppTheme] and non-context
/// utilities such as [AppEasyLoading].
class AppColors {
  // Light palette — architectural alabaster + deep ink navy + purpose-coded accents
  static const Color primary = Color(0xFF111C33);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primarySoftLight = Color(0xFFE8EDF5);
  static const Color secondary = Color(0xFF1E3A5F);
  static const Color accent = Color(0xFF047857);
  static const Color onAccent = Color(0xFFFFFFFF);

  static const Color backgroundLight = Color(0xFFF6F7F9);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color mutedLight = Color(0xFFECEFF3);
  static const Color foregroundLight = Color(0xFF0B1220);
  static const Color mutedForegroundLight = Color(0xFF4A5568);
  static const Color borderLight = Color(0xFFDFE4EC);

  // Editorial masthead band (deep ink canvas for Dashboard & Auth)
  static const Color mastheadLight = Color(0xFF0F172A);
  static const Color mastheadSurfaceLight = Color(0xFF1A253D);
  static const Color mastheadForegroundLight = Color(0xFFF8FAFC);
  static const Color mastheadMutedLight = Color(0xFFA8B6CE);
  static const Color mastheadBorderLight = Color(0xFF283652);

  // Purpose-coded functional accents (Light, all >= 4.5:1 WCAG AA)
  static const Color mealLight = Color(0xFF92400E);
  static const Color mealBgLight = Color(0xFFFEF3C7);
  static const Color expenseLight = Color(0xFF1D4ED8);
  static const Color expenseBgLight = Color(0xFFE8F0FE);
  static const Color advanceLight = Color(0xFF047857);
  static const Color advanceBgLight = Color(0xFFE4F7F0);
  static const Color dueLight = Color(0xFFBE123C);
  static const Color dueBgLight = Color(0xFFFDECEE);
  static const Color settledBgLight = Color(0xFFEAEEF4);

  static const Color destructiveLight = Color(0xFFDC2626);
  static const Color destructiveInkLight = Color(0xFFB91C1C);
  static const Color destructiveBgLight = Color(0xFFFEE2E2);
  static const Color shadowLight = Color(0x100B1220);

  // Dark palette — deep graphite slate + crisp blue primary + luminous accents
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryInkDark = Color(0xFF93C5FD);
  static const Color primarySoftDark = Color(0xFF172540);
  static const Color secondaryDark = Color(0xFF60A5FA);

  static const Color backgroundDark = Color(0xFF0C1118);
  static const Color cardDark = Color(0xFF141C27);
  static const Color mutedDark = Color(0xFF1C2635);
  static const Color foregroundDark = Color(0xFFF3F6FA);
  static const Color mutedForegroundDark = Color(0xFFA6B4C8);
  static const Color borderDark = Color(0xFF273447);

  static const Color mastheadDark = Color(0xFF111A29);
  static const Color mastheadSurfaceDark = Color(0xFF1B273C);
  static const Color mastheadForegroundDark = Color(0xFFF8FAFC);
  static const Color mastheadMutedDark = Color(0xFFA6B4C8);
  static const Color mastheadBorderDark = Color(0xFF2B3B54);

  static const Color mealDark = Color(0xFFFCD34D);
  static const Color mealBgDark = Color(0xFF33240C);
  static const Color expenseDark = Color(0xFF93C5FD);
  static const Color expenseBgDark = Color(0xFF162646);
  static const Color advanceDark = Color(0xFF34D399);
  static const Color advanceBgDark = Color(0xFF0D2E25);
  static const Color dueDark = Color(0xFFFDA4AF);
  static const Color dueBgDark = Color(0xFF3B131E);
  static const Color settledBgDark = Color(0xFF1E293B);

  static const Color destructiveDark = Color(0xFFB91C1C);
  static const Color destructiveInkDark = Color(0xFFFCA5A5);
  static const Color destructiveBgDark = Color(0xFF3F151A);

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
  static const double railBreakpoint = 768;
  static const double maxContentWidth = 760;
  static const double maxAuthWidth = 440;
  static const double minTouchTarget = 48;

  KhataSpace._();
}

/// Corner radius tokens.
class KhataRadius {
  static const double control = 10;
  static const double card = 16;
  static const double bento = 20;
  static const double sheet = 24;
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
