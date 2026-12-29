import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  final errorMessage = RxnString();
  final successMessage = RxnString();

  void clearMessages() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
    if (successMessage.value != null) {
      successMessage.value = null;
    }
  }

  String? validateEmail(String? value) => AuthValidators.validateEmail(value);

  Future<void> submitResetRequest() async {
    if (isLoading.value) return;
    clearMessages();

    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final targetEmail = emailController.text.trim();
    isLoading.value = true;
    try {
      await _authViewModel.sendPasswordResetEmail(email: targetEmail);
      successMessage.value =
          'Password reset instructions have been sent to $targetEmail.';
    } on AppAuthException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value =
          'Unable to send password reset email. Please try again.';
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
