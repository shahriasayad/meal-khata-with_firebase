import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/local/hive/hive_service.dart';
import '../../l10n/app_localizations.dart';

/// Persists and broadcasts the user's selected UI locale locally via Hive.
/// Never touches Firestore or Firebase Auth.
class LocaleController extends GetxController {
  LocaleController({HiveService? hiveService})
    : _hiveService = hiveService ?? HiveService.instance;

  static const Locale englishLocale = Locale('en');
  static const Locale banglaLocale = Locale('bn');

  final HiveService _hiveService;
  final locale = englishLocale.obs;

  static LocaleController get instance => Get.isRegistered<LocaleController>()
      ? Get.find<LocaleController>()
      : Get.put(LocaleController(), permanent: true);

  static Locale get currentLocale => Get.isRegistered<LocaleController>()
      ? Get.find<LocaleController>().locale.value
      : englishLocale;

  static bool get isCurrentBangla => currentLocale.languageCode == 'bn';

  static AppLocalizations get currentL10n =>
      lookupAppLocalizations(currentLocale);

  bool get isBangla => locale.value.languageCode == 'bn';
  String get languageCode => locale.value.languageCode;

  @override
  void onInit() {
    super.onInit();
    _loadSavedLocale();
  }

  void _loadSavedLocale() {
    final savedCode = _hiveService.languageCode;
    final resolved = savedCode == 'bn' ? banglaLocale : englishLocale;
    locale.value = resolved;
    Intl.defaultLocale = resolved.languageCode;
  }

  Future<void> setLocale(Locale nextLocale) async {
    final resolved = nextLocale.languageCode == 'bn'
        ? banglaLocale
        : englishLocale;
    if (locale.value.languageCode == resolved.languageCode) {
      return;
    }
    _hiveService.languageCode = resolved.languageCode;
    locale.value = resolved;
    Intl.defaultLocale = resolved.languageCode;
    await Get.updateLocale(resolved);
  }

  Future<void> setLanguageCode(String code) =>
      setLocale(code == 'bn' ? banglaLocale : englishLocale);

  Future<void> toggleLanguage() =>
      setLocale(isBangla ? englishLocale : banglaLocale);
}
