import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Semantic theme extension for Kitchen Ledger surfaces, status chips, and ink
/// colors across both light and dark modes.
@immutable
class KhataColors extends ThemeExtension<KhataColors> {
  final Color primary;
  final Color onPrimary;
  final Color primaryInk;
  final Color primarySoft;
  final Color secondary;
  final Color canvas;
  final Color card;
  final Color muted;
  final Color foreground;
  final Color mutedForeground;
  final Color border;
  final Color advance;
  final Color advanceBg;
  final Color due;
  final Color dueBg;
  final Color settled;
  final Color settledBg;
  final Color destructive;
  final Color destructiveInk;
  final Color destructiveBg;
  final Color shadow;
  final bool isDark;

  const KhataColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryInk,
    required this.primarySoft,
    required this.secondary,
    required this.canvas,
    required this.card,
    required this.muted,
    required this.foreground,
    required this.mutedForeground,
    required this.border,
    required this.advance,
    required this.advanceBg,
    required this.due,
    required this.dueBg,
    required this.settled,
    required this.settledBg,
    required this.destructive,
    required this.destructiveInk,
    required this.destructiveBg,
    required this.shadow,
    required this.isDark,
  });

  static const KhataColors light = KhataColors(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryInk: AppColors.primary,
    primarySoft: AppColors.primarySoftLight,
    secondary: AppColors.secondary,
    canvas: AppColors.backgroundLight,
    card: AppColors.cardLight,
    muted: AppColors.mutedLight,
    foreground: AppColors.foregroundLight,
    mutedForeground: AppColors.mutedForegroundLight,
    border: AppColors.borderLight,
    advance: AppColors.advanceLight,
    advanceBg: AppColors.advanceBgLight,
    due: AppColors.dueLight,
    dueBg: AppColors.dueBgLight,
    settled: AppColors.mutedForegroundLight,
    settledBg: AppColors.settledBgLight,
    destructive: AppColors.destructiveLight,
    destructiveInk: AppColors.destructiveInkLight,
    destructiveBg: AppColors.destructiveBgLight,
    shadow: AppColors.shadowLight,
    isDark: false,
  );

  static const KhataColors dark = KhataColors(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryInk: AppColors.primaryInkDark,
    primarySoft: AppColors.primarySoftDark,
    secondary: AppColors.secondaryDark,
    canvas: AppColors.backgroundDark,
    card: AppColors.cardDark,
    muted: AppColors.mutedDark,
    foreground: AppColors.foregroundDark,
    mutedForeground: AppColors.mutedForegroundDark,
    border: AppColors.borderDark,
    advance: AppColors.advanceDark,
    advanceBg: AppColors.advanceBgDark,
    due: AppColors.dueDark,
    dueBg: AppColors.dueBgDark,
    settled: AppColors.mutedForegroundDark,
    settledBg: AppColors.settledBgDark,
    destructive: AppColors.destructiveDark,
    destructiveInk: AppColors.destructiveInkDark,
    destructiveBg: AppColors.destructiveBgDark,
    shadow: Colors.transparent,
    isDark: true,
  );

  List<BoxShadow> get cardShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ];

  @override
  KhataColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryInk,
    Color? primarySoft,
    Color? secondary,
    Color? canvas,
    Color? card,
    Color? muted,
    Color? foreground,
    Color? mutedForeground,
    Color? border,
    Color? advance,
    Color? advanceBg,
    Color? due,
    Color? dueBg,
    Color? settled,
    Color? settledBg,
    Color? destructive,
    Color? destructiveInk,
    Color? destructiveBg,
    Color? shadow,
    bool? isDark,
  }) {
    return KhataColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryInk: primaryInk ?? this.primaryInk,
      primarySoft: primarySoft ?? this.primarySoft,
      secondary: secondary ?? this.secondary,
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      muted: muted ?? this.muted,
      foreground: foreground ?? this.foreground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      border: border ?? this.border,
      advance: advance ?? this.advance,
      advanceBg: advanceBg ?? this.advanceBg,
      due: due ?? this.due,
      dueBg: dueBg ?? this.dueBg,
      settled: settled ?? this.settled,
      settledBg: settledBg ?? this.settledBg,
      destructive: destructive ?? this.destructive,
      destructiveInk: destructiveInk ?? this.destructiveInk,
      destructiveBg: destructiveBg ?? this.destructiveBg,
      shadow: shadow ?? this.shadow,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  KhataColors lerp(ThemeExtension<KhataColors>? other, double t) {
    if (other is! KhataColors) return this;
    return KhataColors(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      primaryInk: Color.lerp(primaryInk, other.primaryInk, t) ?? primaryInk,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t) ?? primarySoft,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      card: Color.lerp(card, other.card, t) ?? card,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      foreground: Color.lerp(foreground, other.foreground, t) ?? foreground,
      mutedForeground:
          Color.lerp(mutedForeground, other.mutedForeground, t) ??
          mutedForeground,
      border: Color.lerp(border, other.border, t) ?? border,
      advance: Color.lerp(advance, other.advance, t) ?? advance,
      advanceBg: Color.lerp(advanceBg, other.advanceBg, t) ?? advanceBg,
      due: Color.lerp(due, other.due, t) ?? due,
      dueBg: Color.lerp(dueBg, other.dueBg, t) ?? dueBg,
      settled: Color.lerp(settled, other.settled, t) ?? settled,
      settledBg: Color.lerp(settledBg, other.settledBg, t) ?? settledBg,
      destructive: Color.lerp(destructive, other.destructive, t) ?? destructive,
      destructiveInk:
          Color.lerp(destructiveInk, other.destructiveInk, t) ?? destructiveInk,
      destructiveBg:
          Color.lerp(destructiveBg, other.destructiveBg, t) ?? destructiveBg,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension KhataThemeContext on BuildContext {
  KhataColors get khata {
    final ext = Theme.of(this).extension<KhataColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? KhataColors.dark
        : KhataColors.light;
  }

  TextTheme get khataText => Theme.of(this).textTheme;

  /// Tabular numeric amount style for hero figures, KPI values, and ledger rows.
  TextStyle khataAmountStyle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double height = 1.2,
  }) {
    return TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color ?? khata.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
