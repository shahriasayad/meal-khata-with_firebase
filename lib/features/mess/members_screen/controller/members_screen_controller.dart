import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/membership_model.dart';
import '../../../../data/models/mess_models.dart';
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

  static MembersScreenController get instance =>
      Get.isRegistered<MembersScreenController>()
      ? Get.find<MembersScreenController>()
      : Get.put(MembersScreenController());

  bool get canManageMembers =>
      _authViewModel.hasPermission(AppPermission.manageMembers);

  bool get canOpenInvitations =>
      _authViewModel.hasPermission(AppPermission.manageInvitations) &&
      _authViewModel.hasActiveGroup;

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

  void addMember(String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.addMember(name);
  }

  void updateMember(String id, String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.updateMember(id, name);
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
    _viewModel.reorderMembers(oldIndex, newIndex);
  }

  @override
  void onClose() {
    nameInputController.dispose();
    super.onClose();
  }
}
