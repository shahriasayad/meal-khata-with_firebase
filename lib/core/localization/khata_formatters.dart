import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Pure presentation-layer date, number, and currency formatters for English
/// and Bangla. Database storage and Firestore keys always remain ASCII/ISO.
class KhataFormatters {
  static const List<String> _enMonthsFull = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _enMonthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _bnMonthsFull = <String>[
    'জানুয়ারি',
    'ফেব্রুয়ারি',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টেম্বর',
    'অক্টোবর',
    'নভেম্বর',
    'ডিসেম্বর',
  ];

  static const List<String> _bnMonthsShort = <String>[
    'জানু',
    'ফেব্রু',
    'মার্চ',
    'এপ্রি',
    'মে',
    'জুন',
    'জুলাই',
    'আগ',
    'সেপ্টে',
    'অক্টো',
    'নভে',
    'ডিসে',
  ];

  static const List<String> _enWeekdaysFull = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _enWeekdaysShort = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _enWeekdaysRibbon = <String>[
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
    'Su',
  ];

  static const List<String> _bnWeekdaysFull = <String>[
    'সোমবার',
    'মঙ্গলবার',
    'বুধবার',
    'বৃহস্পতিবার',
    'শুক্রবার',
    'শনিবার',
    'রবিবার',
  ];

  static const List<String> _bnWeekdaysShort = <String>[
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহ',
    'শুক্র',
    'শনি',
    'রবি',
  ];

  static const Map<String, String> _bnDigits = <String, String>{
    '0': '০',
    '1': '১',
    '2': '২',
    '3': '৩',
    '4': '৪',
    '5': '৫',
    '6': '৬',
    '7': '৭',
    '8': '৮',
    '9': '৯',
  };

  static bool isBangla(Locale locale) => locale.languageCode == 'bn';

  /// Converts ASCII digits `0-9` to Bangla numerals `০-৯` when in Bangla mode.
  static String localizeDigits(String input, Locale locale) {
    if (!isBangla(locale)) return input;
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      buffer.write(_bnDigits[ch] ?? ch);
    }
    return buffer.toString();
  }

  static String formatFixed(
    num value,
    Locale locale, {
    int fractionDigits = 0,
  }) {
    return localizeDigits(value.toStringAsFixed(fractionDigits), locale);
  }

  static String formatInt(int value, Locale locale) =>
      localizeDigits(value.toString(), locale);

  static String formatCurrency(
    num value,
    String currencySymbol,
    Locale locale, {
    int fractionDigits = 0,
  }) {
    return '$currencySymbol${formatFixed(value, locale, fractionDigits: fractionDigits)}';
  }

  static String formatMonthKey(
    String yyyyMM,
    Locale locale,
    AppLocalizations l10n,
  ) {
    final parts = yyyyMM.split('-');
    if (parts.length < 2) return l10n.invalidMonth;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return l10n.invalidMonth;
    }
    final monthName = isBangla(locale)
        ? _bnMonthsFull[month - 1]
        : _enMonthsFull[month - 1];
    return '$monthName ${localizeDigits(year.toString(), locale)}';
  }

  static String formatMonthYear(DateTime date, Locale locale) {
    final monthName = isBangla(locale)
        ? _bnMonthsFull[date.month - 1]
        : _enMonthsFull[date.month - 1];
    return '$monthName ${localizeDigits(date.year.toString(), locale)}';
  }

  static String formatMonthNumberName(String mm, Locale locale) {
    final month = int.tryParse(mm);
    if (month == null || month < 1 || month > 12) {
      return localizeDigits(mm, locale);
    }
    return isBangla(locale)
        ? _bnMonthsFull[month - 1]
        : _enMonthsFull[month - 1];
  }

  static String formatWeekdayRibbon(DateTime date, Locale locale) {
    final idx = date.weekday - 1;
    return isBangla(locale) ? _bnWeekdaysShort[idx] : _enWeekdaysRibbon[idx];
  }

  static String formatWeekdayFull(DateTime date, Locale locale) {
    final idx = date.weekday - 1;
    return isBangla(locale) ? _bnWeekdaysFull[idx] : _enWeekdaysFull[idx];
  }

  static String formatDateFull(DateTime date, Locale locale) {
    final weekday = formatWeekdayFull(date, locale);
    final day = localizeDigits(date.day.toString().padLeft(2, '0'), locale);
    final month = isBangla(locale)
        ? _bnMonthsFull[date.month - 1]
        : _enMonthsFull[date.month - 1];
    final year = localizeDigits(date.year.toString(), locale);
    return '$weekday, $day $month $year';
  }

  static String formatDateShort(DateTime date, Locale locale) {
    final day = localizeDigits(date.day.toString().padLeft(2, '0'), locale);
    final month = isBangla(locale)
        ? _bnMonthsShort[date.month - 1]
        : _enMonthsShort[date.month - 1];
    final year = localizeDigits(date.year.toString(), locale);
    return '$day $month $year';
  }

  static String formatDayMonth(DateTime date, Locale locale) {
    final day = localizeDigits(date.day.toString().padLeft(2, '0'), locale);
    final month = isBangla(locale)
        ? _bnMonthsShort[date.month - 1]
        : _enMonthsShort[date.month - 1];
    return '$day $month';
  }

  static String formatWeekdayDayMonth(DateTime date, Locale locale) {
    final weekday = formatWeekdayFull(date, locale);
    final day = localizeDigits(date.day.toString(), locale);
    final month = isBangla(locale)
        ? _bnMonthsShort[date.month - 1]
        : _enMonthsShort[date.month - 1];
    return '$weekday, $day $month';
  }

  static String formatExpenseDateHeading(
    String rawDate,
    Locale locale,
    AppLocalizations l10n,
  ) {
    try {
      final parsed = DateFormat('yyyy-MM-dd').parse(rawDate);
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      if (parsed.year == now.year &&
          parsed.month == now.month &&
          parsed.day == now.day) {
        return l10n.todayDateHeading(formatDayMonth(parsed, locale));
      }
      if (parsed.year == yesterday.year &&
          parsed.month == yesterday.month &&
          parsed.day == yesterday.day) {
        return l10n.yesterdayDateHeading(formatDayMonth(parsed, locale));
      }
      final wd = isBangla(locale)
          ? _bnWeekdaysShort[parsed.weekday - 1]
          : _enWeekdaysShort[parsed.weekday - 1];
      return '$wd, ${formatDateShort(parsed, locale)}';
    } catch (_) {
      return localizeDigits(rawDate, locale);
    }
  }

  static String formatTime12h(DateTime date, Locale locale) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hh = localizeDigits(hour12.toString().padLeft(2, '0'), locale);
    final mm = localizeDigits(date.minute.toString().padLeft(2, '0'), locale);
    if (!isBangla(locale)) {
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return '$hh:$mm $period';
    }
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $period';
  }

  static String formatDateTime(DateTime date, Locale locale) {
    return '${formatDateShort(date, locale)} · ${formatTime12h(date, locale)}';
  }

  static String formatShortDateTime(DateTime date, Locale locale) {
    return '${formatDayMonth(date, locale)} · ${formatTime12h(date, locale)}';
  }

  static String formatIsoDateDisplay(String yyyyMMdd, Locale locale) {
    try {
      final parsed = DateFormat('yyyy-MM-dd').parse(yyyyMMdd);
      return formatDateShort(parsed, locale);
    } catch (_) {
      return localizeDigits(yyyyMMdd, locale);
    }
  }

  KhataFormatters._();
}
