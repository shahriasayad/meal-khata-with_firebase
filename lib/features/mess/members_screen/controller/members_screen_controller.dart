import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/membership_model.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';
import '../../invitations_screen/controller/invitations_screen_controller.dart';
import '../../invitations_screen/screen/invitations_screen.dart';

class MembersScreenController extends GetxController {
  MembersScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;

  final nameInputController = TextEditingController();
  final isBusy = false.obs;

  static MembersScreenController get instance =>
      Get.isRegistered<MembersScreenController>()
      ? Get.find<MembersScreenController>()
      : Get.put(MembersScreenController());

  bool get canManageMembers =>
      _authViewModel.hasPermission(AppPermission.manageMembers);

  bool get canOpenInvitations =>
      _authViewModel.hasPermission(AppPermission.manageInvitations) &&
      _authViewModel.hasActiveGroup;

  bool get isUsingFirestoreMembers => _viewModel.isUsingFirestoreMembers;

  String? get currentUserId => _authViewModel.currentUser.value?.uid;

  void openInvitations() {
    if (!_authViewModel.guardPermission(AppPermission.manageInvitations)) {
      return;
    }
    Get.to(
      () => const InvitationsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<InvitationsScreenController>(
          () => InvitationsScreenController(),
        );
      }),
    );
  }

  List<Member> get members => _viewModel.members.toList();

  MembershipModel? membershipFor(String memberId) {
    return _viewModel.memberships.firstWhereOrNull((m) => m.userId == memberId);
  }

  bool isMemberManager(String memberId) {
    final membership = membershipFor(memberId);
    if (membership != null) {
      return membership.isManager;
    }
    return _authViewModel.activeGroup.value?.managerUid == memberId;
  }

  bool isCurrentUser(String memberId) =>
      currentUserId != null && currentUserId == memberId;

  bool canDeleteMember(String memberId) {
    if (!canManageMembers) return false;
    if (isCurrentUser(memberId) || isMemberManager(memberId)) return false;
    return true;
  }

  void prepareMemberInput(Member? existing) {
    nameInputController.text = existing?.name ?? '';
  }

  Future<bool> addMemberAsync(String name) async {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) {
      return false;
    }
    if (isBusy.value) return false;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    try {
      await _viewModel.addMemberAsync(name);
      unawaited(AppEasyLoading.showSuccess(l10n.memberAdded));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToAddMember));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void addMember(String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.addMember(name);
  }

  Future<bool> updateMemberAsync(String id, String name) async {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) {
      return false;
    }
    if (isBusy.value) return false;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    try {
      await _viewModel.updateMemberAsync(id, name);
      unawaited(AppEasyLoading.showSuccess(l10n.memberUpdated));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToUpdateMember));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void updateMember(String id, String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.updateMember(id, name);
  }

  Future<bool> deleteMemberAsync(String id) async {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) {
      return false;
    }
    final l10n = LocaleController.currentL10n;
    if (isCurrentUser(id) || isMemberManager(id)) {
      unawaited(AppEasyLoading.showError(l10n.transferBeforeRemovingManager));
      return false;
    }
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      await _viewModel.deleteMemberAsync(id);
      unawaited(AppEasyLoading.showSuccess(l10n.memberRemoved));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToRemoveMember));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void deleteMember(String id) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    if (isCurrentUser(id) || isMemberManager(id)) {
      unawaited(
        AppEasyLoading.showError(
          LocaleController.currentL10n.transferBeforeRemovingManager,
        ),
      );
      return;
    }
    _viewModel.deleteMember(id);
  }

  void reorderMembers(int oldIndex, int newIndex) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    unawaited(
      _viewModel.reorderMembersAsync(oldIndex, newIndex).catchError((_) {
        unawaited(
          AppEasyLoading.showError(
            LocaleController.currentL10n.unableToSaveMemberOrder,
          ),
        );
      }),
    );
  }

  @override
  void onClose() {
    nameInputController.dispose();
    super.onClose();
  }
}
