import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../utils/auth_validators.dart';
import '../../view_models/auth_view_model.dart';

class MemberOnboardingScreenController extends GetxController {
  MemberOnboardingScreenController()
    : _authViewModel = Get.find<AuthViewModel>();

  final AuthViewModel _authViewModel;

  static MemberOnboardingScreenController get instance =>
      Get.isRegistered<MemberOnboardingScreenController>()
      ? Get.find<MemberOnboardingScreenController>()
      : Get.put(MemberOnboardingScreenController());

  final formKey = GlobalKey<FormState>();
  final codeController = TextEditingController();
  final isBusy = false.obs;

  bool get isPendingApproval => _authViewModel.isPendingApproval;
  String get displayName => _authViewModel.displayName;
  String get email => _authViewModel.email;

  String? validateInvitationCode(String? value) =>
      AuthValidators.validateInvitationCode(value);

  Future<void> redeemCode() async {
    if (isBusy.value) return;

    final isValid = formKey.currentState?.validate() ?? false;
    final codeError = validateInvitationCode(codeController.text);
    if (codeError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(
          codeError ?? 'Please enter a valid invitation code.',
        ),
      );
      return;
    }

    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Validating invitation...'));
    try {
      final membership = await _authViewModel.redeemInvitationForCurrentUser(
        codeController.text,
      );
      codeController.clear();
      if (membership.isPending) {
        unawaited(
          AppEasyLoading.showInfo(
            'Invitation redeemed. Waiting for Manager approval.',
          ),
        );
      } else {
        unawaited(
          AppEasyLoading.showSuccess('Joined mess group successfully.'),
        );
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to redeem invitation code. Please try again.',
        ),
      );
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> refreshApprovalStatus() async {
    if (isBusy.value) return;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Checking status...'));
    try {
      await _authViewModel.refreshRoleContext();
      if (_authViewModel.canEnterProtectedApp) {
        unawaited(AppEasyLoading.showSuccess('Membership approved!'));
      } else if (_authViewModel.isPendingApproval) {
        unawaited(
          AppEasyLoading.showInfo('Still awaiting Manager approval.'),
        );
      } else {
        unawaited(
          AppEasyLoading.showError('Membership request was not approved.'),
        );
      }
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> signOut() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _authViewModel.signOut();
      unawaited(AppEasyLoading.showSuccess('Signed out successfully.'));
    } finally {
      isBusy.value = false;
    }
  }

  @override
  void onClose() {
    codeController.dispose();
    super.onClose();
  }
}
