import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/invitation_model.dart';
import '../../../../data/models/membership_model.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../auth/utils/auth_validators.dart';
import '../../../auth/view_models/auth_view_model.dart';

class InvitationsScreenController extends GetxController {
  InvitationsScreenController() : _authViewModel = Get.find<AuthViewModel>();

  static const int pageSize = 25;

  final AuthViewModel _authViewModel;

  static InvitationsScreenController get instance =>
      Get.isRegistered<InvitationsScreenController>()
      ? Get.find<InvitationsScreenController>()
      : Get.put(InvitationsScreenController());

  final invitations = <InvitationModel>[].obs;
  final pendingRequests = <MembershipModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMoreInvitations = false.obs;
  final isActionBusy = false.obs;
  Object? _lastInvitationCursor;

  // Generation options
  final requireApproval = true.obs;

  bool get canManageInvitations =>
      _authViewModel.hasPermission(AppPermission.manageInvitations);

  bool get canApproveRequests =>
      _authViewModel.hasPermission(AppPermission.approveMembershipRequests);

  String get activeGroupName =>
      _authViewModel.activeGroup.value?.name ?? 'Mess Group';

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void resetSessionState() {
    invitations.clear();
    pendingRequests.clear();
    isLoading.value = false;
    isLoadingMore.value = false;
    hasMoreInvitations.value = false;
    isActionBusy.value = false;
    _lastInvitationCursor = null;
  }

  void setRequireApproval(bool value) {
    requireApproval.value = value;
  }

  Future<void> loadData() async {
    if (!canManageInvitations || isLoading.value) return;
    isLoading.value = true;
    _lastInvitationCursor = null;
    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _authViewModel.fetchActiveGroupInvitationsPage(limit: pageSize),
        _authViewModel.fetchPendingMembershipRequests(),
      ]);
      final page = results[0] as InvitationPage;
      final fetchedPending = results[1] as List<MembershipModel>;
      invitations.assignAll(page.items);
      _lastInvitationCursor = page.lastCursor;
      hasMoreInvitations.value = page.hasMore;
      pendingRequests.assignAll(fetchedPending);
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to load invitations right now.'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreInvitations() async {
    if (!canManageInvitations ||
        !hasMoreInvitations.value ||
        isLoadingMore.value ||
        isLoading.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final page = await _authViewModel.fetchActiveGroupInvitationsPage(
        limit: pageSize,
        startAfterCursor: _lastInvitationCursor,
      );
      final existingIds = invitations.map((i) => i.id).toSet();
      invitations.addAll(page.items.where((i) => !existingIds.contains(i.id)));
      _lastInvitationCursor = page.lastCursor;
      hasMoreInvitations.value = page.hasMore;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to load older invitations.'),
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<GeneratedInvitationResult?> generateInvitation({
    String? inviteeEmail,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageInvitations)) {
      return null;
    }
    if (isActionBusy.value) return null;

    final trimmedEmail = inviteeEmail?.trim() ?? '';
    if (trimmedEmail.isNotEmpty) {
      final emailError = AuthValidators.validateEmail(trimmedEmail);
      if (emailError != null) {
        unawaited(AppEasyLoading.showError(emailError));
        return null;
      }
    }

    isActionBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Generating invitation...'));
    try {
      final result = await _authViewModel.generateInvitation(
        validity: const Duration(days: 36500),
        requiresApproval: requireApproval.value,
        inviteeEmail: trimmedEmail.isEmpty ? null : trimmedEmail,
      );
      invitations.insert(0, result.invitation);
      unawaited(AppEasyLoading.showSuccess('Invitation code generated.'));
      return result;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return null;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return null;
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to generate invitation.'));
      return null;
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    unawaited(AppEasyLoading.showSuccess('Invitation code copied.'));
  }

  Future<void> revokeInvitation(String invitationId) async {
    if (!_authViewModel.guardPermission(AppPermission.manageInvitations)) {
      return;
    }
    if (isActionBusy.value) return;

    isActionBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Revoking invitation...'));
    try {
      await _authViewModel.revokeGroupInvitation(invitationId);
      final index = invitations.indexWhere((i) => i.id == invitationId);
      if (index != -1) {
        invitations[index] = invitations[index].copyWith(
          status: InvitationStatus.revoked,
        );
        invitations.refresh();
      }
      unawaited(AppEasyLoading.showSuccess('Invitation revoked.'));
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to revoke invitation.'));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> approveRequest(String userId) async {
    if (!_authViewModel.guardPermission(
      AppPermission.approveMembershipRequests,
    )) {
      return;
    }
    if (isActionBusy.value) return;

    isActionBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Approving member...'));
    try {
      await _authViewModel.approveMembershipRequest(userId);
      pendingRequests.removeWhere((m) => m.userId == userId);
      unawaited(AppEasyLoading.showSuccess('Member approved.'));
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to approve member.'));
    } finally {
      isActionBusy.value = false;
    }
  }

  Future<void> rejectRequest(String userId) async {
    if (!_authViewModel.guardPermission(
      AppPermission.approveMembershipRequests,
    )) {
      return;
    }
    if (isActionBusy.value) return;

    isActionBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Rejecting request...'));
    try {
      await _authViewModel.rejectMembershipRequest(userId);
      pendingRequests.removeWhere((m) => m.userId == userId);
      unawaited(AppEasyLoading.showSuccess('Membership request rejected.'));
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(AppEasyLoading.showError('Unable to reject request.'));
    } finally {
      isActionBusy.value = false;
    }
  }
}
