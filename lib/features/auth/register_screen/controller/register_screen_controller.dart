import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  final errorMessage = RxnString();

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
  }

  void clearError() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  String? validateName(String? value) => AuthValidators.validateName(value);

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? validatePassword(String? value) =>
      AuthValidators.validateRegistrationPassword(value);

  String? validateConfirmPassword(String? value) =>
      AuthValidators.validateConfirmPassword(passwordController.text, value);

  Future<void> submitRegistration() async {
    if (isLoading.value) return;
    errorMessage.value = null;

    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    isLoading.value = true;
    try {
      await _authViewModel.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      if (Get.key.currentState?.canPop() ?? false) {
        Get.until((route) => route.isFirst);
      }
    } on AppAuthException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Unable to create account. Please try again.';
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
