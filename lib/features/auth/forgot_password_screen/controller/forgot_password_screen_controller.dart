import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../utils/auth_validators.dart';
import '../../view_models/auth_view_model.dart';

class ForgotPasswordScreenController extends GetxController {
  ForgotPasswordScreenController({String initialEmail = ''})
    : _authViewModel = Get.find<AuthViewModel>(),
      emailController = TextEditingController(text: initialEmail);

  final AuthViewModel _authViewModel;

  static ForgotPasswordScreenController get instance =>
      Get.isRegistered<ForgotPasswordScreenController>()
      ? Get.find<ForgotPasswordScreenController>()
      : Get.put(ForgotPasswordScreenController());

  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController;

  final isLoading = false.obs;

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  Future<void> submitResetRequest() async {
    if (isLoading.value) return;

    final isValid = formKey.currentState?.validate() ?? false;
    final emailError = validateEmail(emailController.text);
    if (emailError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(
          emailError ?? 'Please enter a valid email address.',
        ),
      );
      return;
    }

    final targetEmail = emailController.text.trim();
    isLoading.value = true;
    unawaited(AppEasyLoading.showLoading('Sending reset link...'));
    try {
      await _authViewModel.sendPasswordResetEmail(email: targetEmail);
      unawaited(
        AppEasyLoading.showSuccess(
          'Password reset instructions have been sent to $targetEmail.',
        ),
      );
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to send password reset email. Please try again.',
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
    emailController.dispose();
    super.onClose();
  }
}
