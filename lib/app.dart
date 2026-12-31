import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/localization/l10n_extensions.dart';
import 'core/localization/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_easy_loading.dart';
import 'core/utils/screen_util.dart';
import 'features/auth/auth_gate/screen/auth_gate_screen.dart';
import 'features/auth/view_models/auth_view_model.dart';
import 'features/mess/view_models/mess_view_model.dart';
import 'l10n/app_localizations.dart';

class MessApp extends StatelessWidget {
  const MessApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController(), permanent: true);
    if (!Get.isRegistered<AuthViewModel>()) {
      Get.put(AuthViewModel(), permanent: true);
    }
    if (!Get.isRegistered<MessViewModel>()) {
      Get.put(MessViewModel(), permanent: true);
    }

    return Obx(() {
      final activeLocale = localeController.locale.value;
      final isBangla = activeLocale.languageCode == 'bn';
      return GetMaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        locale: activeLocale,
        fallbackLocale: LocaleController.englishLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(isBangla: isBangla),
        darkTheme: AppTheme.dark(isBangla: isBangla),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          AppScreenUtil.init(context);
          return AppEasyLoading.init()(context, child);
        },
        home: const AuthGateScreen(),
      );
    });
  }
}
