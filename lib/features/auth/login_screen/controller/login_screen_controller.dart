import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../forgot_password_screen/controller/forgot_password_screen_controller.dart';
import '../../forgot_password_screen/screen/forgot_password_screen.dart';
import '../../register_screen/controller/register_screen_controller.dart';
import '../../register_screen/screen/register_screen.dart';
import '../../utils/auth_validators.dart';
import '../../view_models/auth_view_model.dart';

class LoginScreenController extends GetxController {
  LoginScreenController() : _authViewModel = Get.find<AuthViewModel>();

  final AuthViewModel _authViewModel;

  static LoginScreenController get instance =>
      Get.isRegistered<LoginScreenController>()
      ? Get.find<LoginScreenController>()
      : Get.put(LoginScreenController());

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordHidden = true.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void resetForm() {
    passwordController.clear();
    isPasswordHidden.value = true;
    isLoading.value = false;
  }

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? validatePassword(String? value) =>
      AuthValidators.validateLoginPassword(value);

  Future<void> submitLogin() async {
    if (isLoading.value) return;
    final l10n = LocaleController.currentL10n;

    final isValid = formKey.currentState?.validate() ?? false;
    final emailError = validateEmail(emailController.text);
    if (emailError != null) {
      unawaited(AppEasyLoading.showError(emailError));
      return;
    }
    final passwordError = validatePassword(passwordController.text);
    if (passwordError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(
          passwordError ?? l10n.validationCheckSignInDetails,
        ),
      );
      return;
    }

    isLoading.value = true;
    try {
      await _authViewModel.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      passwordController.clear();
      unawaited(AppEasyLoading.showSuccess(l10n.msgSignedInSuccess));
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.errAuthUnknown));
    } finally {
      isLoading.value = false;
    }
  }

  void openRegister() {
    Get.to(
      () => const RegisterScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<RegisterScreenController>(() => RegisterScreenController());
      }),
    );
  }

  void openForgotPassword() {
    final prefilledEmail = emailController.text.trim();
    Get.to(
      () => const ForgotPasswordScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ForgotPasswordScreenController>(
          () => ForgotPasswordScreenController(initialEmail: prefilledEmail),
        );
      }),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
