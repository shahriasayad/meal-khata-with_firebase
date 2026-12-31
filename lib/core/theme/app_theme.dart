import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import 'khata_colors.dart';

class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';
  static const List<String> fontFamilyFallback = <String>[
    'Noto Sans Bengali',
    'Kohinoor Bangla',
    'Bangla Sangam MN',
    'Hind Siliguri',
  ];

  static ThemeData light({bool isBangla = false}) =>
      _buildTheme(KhataColors.light, isBangla: isBangla);

  static ThemeData dark({bool isBangla = false}) =>
      _buildTheme(KhataColors.dark, isBangla: isBangla);

  static ThemeData _buildTheme(KhataColors tokens, {bool isBangla = false}) {
    final bool isDark = tokens.isDark;
    final Brightness brightness = isDark ? Brightness.dark : Brightness.light;

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      primaryContainer: tokens.primarySoft,
      onPrimaryContainer: tokens.primaryInk,
      secondary: tokens.secondary,
      onSecondary: Colors.white,
      secondaryContainer: tokens.muted,
      onSecondaryContainer: tokens.foreground,
      tertiary: tokens.advance,
      onTertiary: isDark ? AppColors.backgroundDark : Colors.white,
      tertiaryContainer: tokens.advanceBg,
      onTertiaryContainer: tokens.advance,
      error: tokens.destructive,
      onError: Colors.white,
      errorContainer: tokens.destructiveBg,
      onErrorContainer: tokens.destructiveInk,
      surface: tokens.card,
      onSurface: tokens.foreground,
      onSurfaceVariant: tokens.mutedForeground,
      outline: tokens.border,
      outlineVariant: tokens.border,
      shadow: tokens.shadow,
      scrim: Colors.black,
      inverseSurface: isDark
          ? AppColors.backgroundLight
          : AppColors.backgroundDark,
      onInverseSurface: isDark
          ? AppColors.foregroundLight
          : AppColors.foregroundDark,
      inversePrimary: tokens.primaryInk,
      surfaceContainerLowest: tokens.canvas,
      surfaceContainerLow: tokens.card,
      surfaceContainer: tokens.card,
      surfaceContainerHigh: tokens.muted,
      surfaceContainerHighest: tokens.muted,
    );

    final TextTheme textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: isBangla ? 1.24 : 1.08,
        letterSpacing: isBangla ? 0 : -0.9,
        color: tokens.foreground,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: isBangla ? 1.3 : 1.15,
        letterSpacing: isBangla ? 0 : -0.6,
        color: tokens.foreground,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: isBangla ? 1.32 : 1.2,
        letterSpacing: isBangla ? 0 : -0.35,
        color: tokens.foreground,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: isBangla ? 1.38 : 1.25,
        letterSpacing: isBangla ? 0 : -0.25,
        color: tokens.foreground,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: isBangla ? 1.42 : 1.3,
        letterSpacing: isBangla ? 0 : -0.1,
        color: tokens.foreground,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: isBangla ? 1.42 : 1.3,
        letterSpacing: 0,
        color: tokens.foreground,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: isBangla ? 1.55 : 1.45,
        letterSpacing: 0,
        color: tokens.foreground,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: isBangla ? 1.55 : 1.45,
        letterSpacing: 0,
        color: tokens.foreground,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: isBangla ? 1.5 : 1.4,
        letterSpacing: 0,
        color: tokens.mutedForeground,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: isBangla ? 1.35 : 1.2,
        letterSpacing: 0,
        color: tokens.foreground,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: isBangla ? 1.35 : 1.2,
        letterSpacing: isBangla ? 0 : 0.1,
        color: tokens.mutedForeground,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: isBangla ? 1.35 : 1.2,
        letterSpacing: isBangla ? 0 : 0.35,
        color: tokens.mutedForeground,
      ),
    );

    final BorderRadius controlRadius = BorderRadius.circular(
      KhataRadius.control,
    );
    final BorderRadius cardRadius = BorderRadius.circular(KhataRadius.card);
    final BorderRadius sheetRadius = BorderRadius.circular(KhataRadius.sheet);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      dividerColor: tokens.border,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.foreground,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0.5,
        shadowColor: tokens.shadow,
        elevation: 0,
        centerTitle: false,
        titleSpacing: KhataSpace.lg,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: isBangla ? 0 : -0.4,
        ),
        iconTheme: IconThemeData(color: tokens.foreground, size: 22),
      ),
      cardTheme: CardThemeData(
        color: tokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: tokens.shadow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: tokens.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.mutedForeground,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: tokens.primaryInk,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.mutedForeground.withValues(alpha: 0.75),
        ),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(
          color: tokens.destructiveInk,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: tokens.mutedForeground,
        suffixIconColor: tokens.mutedForeground,
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.primaryInk, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.destructiveInk, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.destructiveInk, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.border.withValues(alpha: 0.6)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          disabledBackgroundColor: tokens.muted,
          disabledForegroundColor: tokens.mutedForeground,
          elevation: 0,
          minimumSize: const Size(KhataSpace.minTouchTarget, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          disabledBackgroundColor: tokens.muted,
          disabledForegroundColor: tokens.mutedForeground,
          elevation: 0,
          minimumSize: const Size(KhataSpace.minTouchTarget, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: tokens.card,
          foregroundColor: tokens.primaryInk,
          disabledForegroundColor: tokens.mutedForeground,
          minimumSize: const Size(KhataSpace.minTouchTarget, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: tokens.border, width: 1.1),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.primaryInk,
          disabledForegroundColor: tokens.mutedForeground,
          minimumSize: const Size(KhataSpace.minTouchTarget, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            KhataSpace.minTouchTarget,
            KhataSpace.minTouchTarget,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        elevation: isDark ? 0 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KhataRadius.card),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return tokens.primarySoft;
            }
            return tokens.card;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return tokens.primaryInk;
            }
            return tokens.mutedForeground;
          }),
          side: WidgetStateProperty.all(
            BorderSide(color: tokens.border, width: 1),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: controlRadius),
          ),
          textStyle: WidgetStateProperty.all(
            textTheme.labelLarge?.copyWith(fontSize: 14),
          ),
          minimumSize: WidgetStateProperty.all(const Size(0, 44)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.card,
        selectedColor: tokens.primarySoft,
        disabledColor: tokens.muted,
        labelStyle: textTheme.labelMedium?.copyWith(color: tokens.foreground),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: tokens.primaryInk,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: tokens.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KhataRadius.pill),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: tokens.primarySoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KhataRadius.pill),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? tokens.primaryInk : tokens.mutedForeground,
            size: 23,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.primaryInk : tokens.mutedForeground,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.card,
        indicatorColor: tokens.primarySoft,
        selectedIconTheme: IconThemeData(color: tokens.primaryInk, size: 23),
        unselectedIconTheme: IconThemeData(
          color: tokens.mutedForeground,
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: tokens.primaryInk,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: tokens.mutedForeground,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 8,
        shape: RoundedRectangleBorder(
          borderRadius: sheetRadius,
          side: BorderSide(color: tokens.border, width: 1),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.mutedForeground,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Colors.black.withValues(alpha: isDark ? 0.7 : 0.45),
        showDragHandle: true,
        dragHandleColor: tokens.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KhataRadius.sheet),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.primaryInk,
        linearTrackColor: tokens.primarySoft,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.onPrimary;
          }
          return tokens.mutedForeground;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.primary;
          }
          return tokens.muted;
        }),
        trackOutlineColor: WidgetStateProperty.all(tokens.border),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? tokens.card : AppColors.primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? tokens.foreground : AppColors.onPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: tokens.mutedForeground,
        textColor: tokens.foreground,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
    );
  }

  AppTheme._();
}
