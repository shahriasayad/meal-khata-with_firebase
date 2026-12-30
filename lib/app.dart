import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/app_easy_loading.dart';
import 'core/utils/screen_util.dart';
import 'features/auth/auth_gate/screen/auth_gate_screen.dart';
import 'features/auth/view_models/auth_view_model.dart';
import 'features/mess/view_models/mess_view_model.dart';

class MessApp extends StatelessWidget {
  const MessApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AuthViewModel>()) {
      Get.put(AuthViewModel(), permanent: true);
    }
    if (!Get.isRegistered<MessViewModel>()) {
      Get.put(MessViewModel(), permanent: true);
    }

    return GetMaterialApp(
      title: 'Mess Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      builder: (context, child) {
        AppScreenUtil.init(context);
        return AppEasyLoading.init()(context, child);
      },
      home: const AuthGateScreen(),
    );
  }
}
