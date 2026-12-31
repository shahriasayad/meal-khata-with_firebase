import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
    isBusy.value = true;
    try {
      await _viewModel.addMemberAsync(name);
      unawaited(AppEasyLoading.showSuccess('Member added.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to add member right now.'),
      );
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
    isBusy.value = true;
    try {
      await _viewModel.updateMemberAsync(id, name);
      unawaited(AppEasyLoading.showSuccess('Member updated.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to update member right now.'),
      );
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
    if (isCurrentUser(id) || isMemberManager(id)) {
      unawaited(
        AppEasyLoading.showError(
          'Transfer the Manager role before removing the Manager.',
        ),
      );
      return false;
    }
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      await _viewModel.deleteMemberAsync(id);
      unawaited(AppEasyLoading.showSuccess('Member removed.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to remove member right now.'),
      );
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
          'Transfer the Manager role before removing the Manager.',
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
          AppEasyLoading.showError('Unable to save new member order.'),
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
