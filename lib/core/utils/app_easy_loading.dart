import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../constants/app_colors.dart';

class AppEasyLoading {
  static TransitionBuilder init() {
    configure();
    return EasyLoading.init();
  }

  static bool get _isMounted => EasyLoading.instance.overlayEntry != null;

  static void configure() {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 36.0
      ..radius = KhataRadius.card
      ..backgroundColor = AppColors.mastheadLight
      ..indicatorColor = AppColors.onPrimary
      ..textColor = AppColors.onPrimary
      ..progressColor = AppColors.onPrimary
      ..maskType = EasyLoadingMaskType.none
      ..userInteractions = true
      ..dismissOnTap = true;
  }

  static Future<void> showLoading([String status = 'Loading...']) {
    if (!_isMounted) return Future<void>.value();
    return EasyLoading.show(
      status: status,
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
  }

  static Future<void> showSuccess(String message) {
    if (!_isMounted) return Future<void>.value();
    return EasyLoading.showSuccess(
      message,
      maskType: EasyLoadingMaskType.none,
      dismissOnTap: true,
    );
  }

  static Future<void> showError(String message) {
    if (!_isMounted) return Future<void>.value();
    return EasyLoading.showError(
      message,
      maskType: EasyLoadingMaskType.none,
      dismissOnTap: true,
    );
  }

  static Future<void> showInfo(String message) {
    if (!_isMounted) return Future<void>.value();
    return EasyLoading.showInfo(
      message,
      maskType: EasyLoadingMaskType.none,
      dismissOnTap: true,
    );
  }

  static Future<void> dismiss({bool animation = true}) {
    if (!_isMounted) return Future<void>.value();
    return EasyLoading.dismiss(animation: animation);
  }

  AppEasyLoading._();
}
