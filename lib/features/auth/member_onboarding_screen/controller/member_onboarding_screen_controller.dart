import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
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
    final l10n = LocaleController.currentL10n;

    final isValid = formKey.currentState?.validate() ?? false;
    final codeError = validateInvitationCode(codeController.text);
    if (codeError != null || !isValid) {
      unawaited(
        AppEasyLoading.showError(codeError ?? l10n.validationInviteCodeRequired),
      );
      return;
    }

    isBusy.value = true;
    try {
      final membership = await _authViewModel.redeemInvitationForCurrentUser(
        codeController.text,
      );
      codeController.clear();
      if (membership.isPending) {
        unawaited(AppEasyLoading.showInfo(l10n.msgInviteRedeemedPending));
      } else {
        unawaited(AppEasyLoading.showSuccess(l10n.msgJoinedGroupSuccess));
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
      unawaited(AppEasyLoading.showError(l10n.msgRedeemInviteFailed));
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> refreshApprovalStatus() async {
    if (isBusy.value) return;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    try {
      await _authViewModel.refreshRoleContext();
      if (_authViewModel.canEnterProtectedApp) {
        unawaited(AppEasyLoading.showSuccess(l10n.msgMembershipApproved));
      } else if (_authViewModel.isPendingApproval) {
        unawaited(AppEasyLoading.showInfo(l10n.msgStillAwaitingApproval));
      } else {
        unawaited(AppEasyLoading.showError(l10n.msgMembershipNotApproved));
      }
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> signOut() async {
    if (isBusy.value) return;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    try {
      await _authViewModel.signOut();
      unawaited(AppEasyLoading.showSuccess(l10n.msgSignedOutSuccess));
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
