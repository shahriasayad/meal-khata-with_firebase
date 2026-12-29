import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  final errorMessage = RxnString();

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void clearError() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  void resetForm() {
    passwordController.clear();
    errorMessage.value = null;
    isPasswordHidden.value = true;
    isLoading.value = false;
  }

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? validatePassword(String? value) =>
      AuthValidators.validateLoginPassword(value);

  Future<void> submitLogin() async {
    if (isLoading.value) return;
    errorMessage.value = null;

    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    isLoading.value = true;
    try {
      await _authViewModel.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      passwordController.clear();
    } on AppAuthException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Authentication failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void openRegister() {
    errorMessage.value = null;
    Get.to(
      () => const RegisterScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<RegisterScreenController>(() => RegisterScreenController());
      }),
    );
  }

  void openForgotPassword() {
    errorMessage.value = null;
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
