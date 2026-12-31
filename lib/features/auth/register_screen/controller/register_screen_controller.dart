import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/membership_model.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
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
  final invitationCodeController = TextEditingController();
  final groupNameController = TextEditingController();

  final selectedRole = MemberRole.member.obs;
  final isLoading = false.obs;
  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;

  bool get isManagerSelected => selectedRole.value.isManager;

  void selectRole(MemberRole role) {
    selectedRole.value = role;
  }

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

  String? validateInvitationCode(String? value) =>
      AuthValidators.validateInvitationCode(value);

  String? validateGroupName(String? value) {
    final l10n = LocaleController.currentL10n;
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return l10n.validationGroupNameRequired;
    }
    if (trimmed.length < 2) {
      return l10n.validationGroupNameMinLength;
    }
    return null;
  }

  Future<void> submitRegistration() async {
    if (isLoading.value) return;
    final l10n = LocaleController.currentL10n;

    final isValid = formKey.currentState?.validate() ?? false;
    final roleSpecificError = isManagerSelected
        ? validateGroupName(groupNameController.text)
        : validateInvitationCode(invitationCodeController.text);

    final validationError =
        validateName(nameController.text) ??
        validateEmail(emailController.text) ??
        validatePassword(passwordController.text) ??
        validateConfirmPassword(confirmPasswordController.text) ??
        roleSpecificError;

    if (validationError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(
          validationError ?? l10n.validationCompleteRequiredFields,
        ),
      );
      return;
    }

    isLoading.value = true;
    try {
      if (isManagerSelected) {
        await _authViewModel.registerAsManagerWithGroup(
          name: nameController.text,
          email: emailController.text,
          password: passwordController.text,
          groupName: groupNameController.text,
        );
        if (Get.key.currentState?.canPop() ?? false) {
          Get.until((route) => route.isFirst);
        }
        unawaited(AppEasyLoading.showSuccess(l10n.msgManagerAccountCreated));
      } else {
        final membership = await _authViewModel.registerWithInvitation(
          name: nameController.text,
          email: emailController.text,
          password: passwordController.text,
          invitationCode: invitationCodeController.text,
        );
        if (Get.key.currentState?.canPop() ?? false) {
          Get.until((route) => route.isFirst);
        }
        if (membership.isPending) {
          unawaited(AppEasyLoading.showInfo(l10n.msgAccountCreatedPending));
        } else {
          unawaited(AppEasyLoading.showSuccess(l10n.msgAccountCreatedSuccess));
        }
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.msgCreateAccountFailed));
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
    invitationCodeController.dispose();
    groupNameController.dispose();
    super.onClose();
  }
}
