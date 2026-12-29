import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../utils/auth_validators.dart';
import '../../view_models/auth_view_model.dart';

class RegisterScreenController extends GetxController {
  RegisterScreenController() : _authViewModel = Get.find<AuthViewModel>();

  final AuthViewModel _authViewModel;

  static RegisterScreenController get instance =>
      Get.isRegistered<RegisterScreenController>()
      ? Get.find<RegisterScreenController>()
      : Get.put(RegisterScreenController());

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
  }

  String? validateName(String? value) => AuthValidators.validateName(value);

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? validatePassword(String? value) =>
      AuthValidators.validateRegistrationPassword(value);

  String? validateConfirmPassword(String? value) =>
      AuthValidators.validateConfirmPassword(passwordController.text, value);

  Future<void> submitRegistration() async {
    if (isLoading.value) return;

    final isValid = formKey.currentState?.validate() ?? false;
    final validationError =
        validateName(nameController.text) ??
        validateEmail(emailController.text) ??
        validatePassword(passwordController.text) ??
        validateConfirmPassword(confirmPasswordController.text);

    if (validationError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(
          validationError ?? 'Please complete all required fields.',
        ),
      );
      return;
    }

    isLoading.value = true;
    unawaited(AppEasyLoading.showLoading('Creating account...'));
    try {
      await _authViewModel.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      if (Get.key.currentState?.canPop() ?? false) {
        Get.until((route) => route.isFirst);
      }
      unawaited(AppEasyLoading.showSuccess('Account created successfully.'));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to create account. Please try again.',
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goBackToLogin() {
    Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
