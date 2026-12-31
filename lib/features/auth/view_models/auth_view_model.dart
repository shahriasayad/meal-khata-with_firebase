import 'dart:async';

import 'package:get/get.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/permissions/role_permissions.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../core/utils/invitation_code_security.dart';
import '../../../data/models/group_model.dart';
import '../../../data/models/invitation_model.dart';
import '../../../data/models/membership_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/group_repository.dart';
import '../../../data/repositories/role_repository.dart';
import '../../mess/contribution_history/controller/contribution_history_controller.dart';
import '../../mess/dashboard_screen/controller/dashboard_screen_controller.dart';
import '../../mess/expense_screen/controller/expense_screen_controller.dart';
import '../../mess/home_screen/controller/home_screen_controller.dart';
import '../../mess/invitations_screen/controller/invitations_screen_controller.dart';
import '../../mess/meal_entry_screen/controller/meal_entry_screen_controller.dart';
import '../../mess/meal_history_report/controller/meal_history_report_controller.dart';
import '../../mess/payment_screen/controller/payment_screen_controller.dart';
import '../../mess/view_models/mess_view_model.dart';
import '../../notes/controller/notes_controller.dart';
import '../login_screen/controller/login_screen_controller.dart';

class AuthViewModel extends GetxController {
  AuthViewModel({
    AuthRepository? repository,
    RoleRepository? roleRepository,
    GroupRepository? groupRepository,
  }) : _repository = repository ?? AuthRepository(),
       _roleRepository = roleRepository ?? RoleRepository(),
       _groupRepository = groupRepository ?? GroupRepository();

  final AuthRepository _repository;
  final RoleRepository _roleRepository;
  final GroupRepository _groupRepository;

  final isInitializing = true.obs;
  final isResolvingSession = false.obs;
  final currentUser = Rxn<AuthSessionUser>();
  final userProfile = Rxn<UserModel>();
  final activeMembership = Rxn<MembershipModel>();
  final userGroups = <GroupModel>[].obs;
  final activeGroup = Rxn<GroupModel>();
  final activeGroupSettings = Rxn<GroupSettingsModel>();

  StreamSubscription<AuthSessionUser?>? _authSubscription;
  StreamSubscription<MembershipModel?>? _membershipSubscription;
  String? _watchedMembershipKey;
  bool _isRegistering = false;
  bool _isSigningIn = false;

  bool get isAuthenticated => currentUser.value != null;

  MemberRole get currentRole {
    if (!isAuthenticated) {
      return MemberRole.member;
    }
    final membership = activeMembership.value;
    if (membership != null) {
      return membership.isActive ? membership.role : MemberRole.member;
    }
    return userProfile.value?.role ?? MemberRole.member;
  }

  bool get isManager =>
      hasPermission(AppPermission.manageMeals) && currentRole.isManager;

  bool get isMember => isAuthenticated && !isManager;

  bool get isPendingApproval =>
      isAuthenticated &&
      !isManager &&
      (activeMembership.value?.isPending ?? false);

  bool get canEnterProtectedApp {
    if (!isAuthenticated) return false;
    if (isManager) return true;
    final membership = activeMembership.value;
    return membership != null && membership.isActive;
  }

  String get roleLabel {
    final l10n = LocaleController.currentL10n;
    return isManager ? l10n.roleManager : l10n.roleMember;
  }

  String? get activeGroupId =>
      activeGroup.value?.id ??
      activeMembership.value?.groupId ??
      userProfile.value?.activeGroupId;

  bool get hasActiveGroup => activeGroup.value != null;

  bool get hasMultipleGroups => userGroups.length > 1;

  bool get canTransferManager {
    final uid = currentUser.value?.uid;
    final group = activeGroup.value;
    return isManager &&
        uid != null &&
        group != null &&
        group.isActive &&
        group.managerUid == uid;
  }

  bool hasPermission(AppPermission permission) {
    return RolePermissionService.hasPermission(
      isAuthenticated: isAuthenticated,
      role: currentRole,
      permission: permission,
      membershipStatus: activeMembership.value?.status,
    );
  }

  bool guardPermission(
    AppPermission permission, {
    String? deniedMessage,
  }) {
    if (hasPermission(permission)) {
      return true;
    }
    unawaited(
      AppEasyLoading.showError(
        deniedMessage ?? LocaleController.currentL10n.onlyManagersCanPerform,
      ),
    );
    return false;
  }

  String get displayName {
    final profileName = userProfile.value?.displayName.trim() ?? '';
    if (profileName.isNotEmpty) return profileName;
    final sessionName = currentUser.value?.displayName.trim() ?? '';
    if (sessionName.isNotEmpty) return sessionName;
    return LocaleController.currentL10n.signedInUser;
  }

  String get email {
    final profileEmail = userProfile.value?.email.trim() ?? '';
    if (profileEmail.isNotEmpty) return profileEmail;
    return currentUser.value?.email.trim() ?? '';
  }

  @override
  void onInit() {
    super.onInit();
    _subscribeToAuthChanges();
  }

  void _subscribeToAuthChanges() {
    final initialUser = _repository.currentUser;
    if (initialUser != null) {
      currentUser.value = initialUser;
    }

    _authSubscription = _repository.authStateChanges().listen(
      (sessionUser) async {
        if ((_isRegistering || _isSigningIn) && sessionUser != null) {
          isInitializing.value = false;
          return;
        }

        if (sessionUser == null) {
          _clearSessionState();
          isResolvingSession.value = false;
          isInitializing.value = false;
          return;
        }

        final needsResolution =
            currentUser.value?.uid != sessionUser.uid ||
            activeMembership.value == null;
        if (needsResolution && !isInitializing.value) {
          isResolvingSession.value = true;
        }
        currentUser.value = sessionUser;

        try {
          await _loadProfileRoleAndGroupSilently(sessionUser);
        } finally {
          isResolvingSession.value = false;
          isInitializing.value = false;
        }
      },
      onError: (_) {
        isResolvingSession.value = false;
        isInitializing.value = false;
      },
    );
  }

  Future<void> _loadProfileRoleAndGroupSilently(
    AuthSessionUser sessionUser,
  ) async {
    try {
      final profile = await _repository.getUserProfile(sessionUser.uid);
      if (currentUser.value?.uid != sessionUser.uid) {
        return;
      }
      final resolvedProfile = profile ?? _fallbackProfile(sessionUser);
      userProfile.value = resolvedProfile;
      await _bindGroupContextForUser(resolvedProfile);
    } catch (_) {
      if (currentUser.value?.uid == sessionUser.uid) {
        userProfile.value ??= _fallbackProfile(sessionUser);
      }
    }
  }

  Future<void> _bindGroupContextForUser(UserModel resolvedProfile) async {
    final loaded = await _groupRepository.getUserGroupsWithMemberships(
      user: resolvedProfile,
    );
    if (currentUser.value?.uid != resolvedProfile.uid) {
      return;
    }
    final groups = loaded.groups;
    userGroups.assignAll(groups);

    if (groups.isEmpty) {
      activeGroup.value = null;
      activeGroupSettings.value = null;
      final fallbackMembership = await _roleRepository
          .resolveActiveMembershipForUser(resolvedProfile);
      if (currentUser.value?.uid == resolvedProfile.uid) {
        activeMembership.value = fallbackMembership;
        if (fallbackMembership != null) {
          _watchMembership(fallbackMembership.groupId, resolvedProfile.uid);
        }
      }
      return;
    }

    final preferredId = resolvedProfile.activeGroupId?.trim();
    final selectedGroup =
        groups.firstWhereOrNull((g) => g.id == preferredId) ?? groups.first;

    activeGroup.value = selectedGroup;

    // Reuse the membership already fetched during getUserGroupsWithMemberships
    // to avoid redundant Firestore document reads on startup.
    final membership =
        loaded.membershipsByGroupId[selectedGroup.id] ??
        await _roleRepository.getGroupMembership(
          groupId: selectedGroup.id,
          userId: resolvedProfile.uid,
        );
    final settings = await _groupRepository.getGroupSettings(
      groupId: selectedGroup.id,
      requesterUid: resolvedProfile.uid,
      verifiedMembership: membership,
    );

    if (currentUser.value?.uid == resolvedProfile.uid) {
      activeMembership.value = membership;
      activeGroupSettings.value = settings;
      _watchMembership(selectedGroup.id, resolvedProfile.uid);
    }
  }

  void _watchMembership(String groupId, String userId) {
    final key = '$groupId::$userId';
    if (_watchedMembershipKey == key && _membershipSubscription != null) {
      return;
    }
    _membershipSubscription?.cancel();
    _watchedMembershipKey = key;

    _membershipSubscription = _roleRepository
        .watchMembership(groupId: groupId, userId: userId)
        .listen((updated) async {
          if (currentUser.value?.uid != userId) return;

          final previous = activeMembership.value;
          activeMembership.value = updated;

          if (updated == null || !updated.isActive) {
            final wasRemoved = updated == null || !updated.isPending;
            if (wasRemoved) {
              userGroups.removeWhere((g) => g.id == groupId);
            }
            if (activeGroup.value?.id == groupId) {
              activeGroup.value = null;
              activeGroupSettings.value = null;
            }
            // If user still has another active group, switch to it; otherwise
            // pop pushed screens so a removed user returns cleanly to onboarding.
            if (wasRemoved && userGroups.isNotEmpty) {
              try {
                await switchActiveGroup(userGroups.first.id);
              } catch (_) {}
            } else if (!canEnterProtectedApp &&
                (Get.key.currentState?.canPop() ?? false)) {
              Get.until((route) => route.isFirst);
            }
            return;
          }

          if (activeGroup.value == null) {
            final profile = userProfile.value;
            if (profile != null) {
              await _bindGroupContextForUser(profile);
            }
            return;
          }

          if (previous != null && previous.role != updated.role) {
            try {
              final refreshedGroup = await _groupRepository.getGroup(
                groupId: groupId,
                requesterUid: userId,
                verifiedMembership: updated,
              );
              if (refreshedGroup != null && currentUser.value?.uid == userId) {
                activeGroup.value = refreshedGroup;
                final idx = userGroups.indexWhere(
                  (g) => g.id == refreshedGroup.id,
                );
                if (idx != -1) {
                  userGroups[idx] = refreshedGroup;
                  userGroups.refresh();
                }
              }
            } catch (_) {}
          }
        }, onError: (_) {});
  }

  /// Keeps local group memberCount in sync with the live synced roster without
  /// issuing extra Firestore reads.
  void syncActiveGroupMemberCount(int activeCount) {
    final group = activeGroup.value;
    if (group == null || activeCount < 0 || group.memberCount == activeCount) {
      return;
    }
    final updated = group.copyWith(memberCount: activeCount);
    activeGroup.value = updated;
    final idx = userGroups.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      userGroups[idx] = updated;
      userGroups.refresh();
    }
  }

  Future<void> refreshRoleContext() async {
    final session = currentUser.value;
    if (session == null) return;
    await _loadProfileRoleAndGroupSilently(session);
  }

  Future<GroupModel> createGroup({
    required String name,
    String currencySymbol = '৳',
  }) async {
    final currentProfile = userProfile.value;
    if (!isAuthenticated || currentProfile == null) {
      throw const RoleAuthorizationException(
        code: 'unauthenticated',
        message: 'Please sign in before creating a group.',
      );
    }

    final effectiveCreator = isManager && !currentProfile.role.isManager
        ? currentProfile.copyWith(role: MemberRole.manager)
        : currentProfile;

    final result = await _groupRepository.createGroup(
      creator: effectiveCreator,
      name: name,
      currencySymbol: currencySymbol,
    );

    final updatedGroupIds = <String>{
      ...currentProfile.groupIds,
      result.group.id,
    }.toList();
    userProfile.value = currentProfile.copyWith(
      activeGroupId: result.group.id,
      groupIds: updatedGroupIds,
      updatedAt: result.group.createdAt,
    );

    userGroups.add(result.group);
    activeGroup.value = result.group;
    activeMembership.value = result.founderMembership;
    activeGroupSettings.value = result.settings;
    _watchMembership(result.group.id, currentProfile.uid);

    return result.group;
  }

  Future<GroupModel> updateActiveGroup({
    String? name,
    GroupStatus? status,
    String? currencySymbol,
  }) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'No active group selected.',
      );
    }

    final updatedGroup = await _groupRepository.updateGroup(
      groupId: group.id,
      managerUid: uid,
      name: name,
      status: status,
      verifiedMembership: activeMembership.value,
      existingGroup: group,
    );

    if (currencySymbol != null && currencySymbol.trim().isNotEmpty) {
      final updatedSettings = await _groupRepository.updateGroupSettings(
        groupId: group.id,
        managerUid: uid,
        currencySymbol: currencySymbol,
        verifiedMembership: activeMembership.value,
        existingSettings: activeGroupSettings.value,
      );
      activeGroupSettings.value = updatedSettings;
    }

    activeGroup.value = updatedGroup;
    final index = userGroups.indexWhere((g) => g.id == updatedGroup.id);
    if (index != -1) {
      userGroups[index] = updatedGroup;
      userGroups.refresh();
    }
    return updatedGroup;
  }

  Future<GroupSettingsModel> updateActiveGroupCategories(
    List<String> expenseCategories,
  ) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'No active group selected.',
      );
    }

    final updatedSettings = await _groupRepository.updateGroupSettings(
      groupId: group.id,
      managerUid: uid,
      expenseCategories: expenseCategories,
      verifiedMembership: activeMembership.value,
      existingSettings: activeGroupSettings.value,
    );
    activeGroupSettings.value = updatedSettings;
    return updatedSettings;
  }

  Future<void> switchActiveGroup(String groupId) async {
    final uid = currentUser.value?.uid;
    final profile = userProfile.value;
    if (uid == null || profile == null) return;
    if (activeGroup.value?.id == groupId) return;

    final group = await _groupRepository.switchActiveGroup(
      uid: uid,
      groupId: groupId,
    );
    final membership = await _roleRepository.getGroupMembership(
      groupId: groupId,
      userId: uid,
    );
    final settings = await _groupRepository.getGroupSettings(
      groupId: groupId,
      requesterUid: uid,
      verifiedMembership: membership,
    );

    userProfile.value = profile.copyWith(activeGroupId: groupId);
    activeGroup.value = group;
    activeMembership.value = membership;
    activeGroupSettings.value = settings;
    _watchMembership(groupId, uid);
  }

  Future<GeneratedInvitationResult> generateInvitation({
    required Duration validity,
    required bool requiresApproval,
    String? inviteeEmail,
  }) async {
    final group = activeGroup.value;
    final profile = userProfile.value;
    if (group == null || profile == null) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'Create a mess group before generating invitations.',
      );
    }

    final result = await _roleRepository.generateInvitationCode(
      groupId: group.id,
      groupName: group.name,
      manager: profile,
      validity: validity,
      requiresApproval: requiresApproval,
      inviteeEmail: inviteeEmail,
      verifiedMembership: activeMembership.value,
    );
    try {
      final updatedSettings = await _groupRepository.updateGroupSettings(
        groupId: group.id,
        managerUid: profile.uid,
        activeInviteCode: result.plainTextCode,
        verifiedMembership: activeMembership.value,
        existingSettings: activeGroupSettings.value,
      );
      activeGroupSettings.value = updatedSettings;
    } catch (_) {}
    return result;
  }

  Future<List<InvitationModel>> fetchActiveGroupInvitations() async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      return <InvitationModel>[];
    }
    return _roleRepository.getGroupInvitations(
      groupId: group.id,
      managerUid: uid,
      verifiedMembership: activeMembership.value,
    );
  }

  Future<InvitationPage> fetchActiveGroupInvitationsPage({
    int limit = 25,
    Object? startAfterCursor,
  }) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      return const InvitationPage(items: <InvitationModel>[], hasMore: false);
    }
    return _roleRepository.getGroupInvitationsPage(
      groupId: group.id,
      managerUid: uid,
      limit: limit,
      startAfterCursor: startAfterCursor,
      verifiedMembership: activeMembership.value,
    );
  }

  Future<void> revokeGroupInvitation(String invitationId) async {
    final uid = currentUser.value?.uid;
    final group = activeGroup.value;
    if (uid == null) return;
    final revoked = await _roleRepository.revokeInvitation(
      invitationId: invitationId,
      managerUid: uid,
      verifiedMembership: activeMembership.value,
    );
    if (group != null &&
        activeGroupSettings.value?.activeInviteCode != null &&
        (revoked.code == activeGroupSettings.value?.activeInviteCode ||
            revoked.codeHash ==
                InvitationCodeSecurity.hashCodeValue(
                  activeGroupSettings.value!.activeInviteCode!,
                ))) {
      try {
        final updatedSettings = await _groupRepository.updateGroupSettings(
          groupId: group.id,
          managerUid: uid,
          clearActiveInviteCode: true,
          verifiedMembership: activeMembership.value,
          existingSettings: activeGroupSettings.value,
        );
        activeGroupSettings.value = updatedSettings;
      } catch (_) {}
    }
  }

  Future<List<MembershipModel>> fetchTransferCandidates() async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null || !canTransferManager) {
      return <MembershipModel>[];
    }

    // Reuse already-synced memberships from MessViewModel when available
    // instead of re-reading the entire members subcollection.
    final List<MembershipModel> members;
    if (Get.isRegistered<MessViewModel>()) {
      final messVm = Get.find<MessViewModel>();
      if (messVm.isUsingFirestoreMembers &&
          messVm.boundMembersGroupId == group.id &&
          messVm.memberships.isNotEmpty) {
        members = messVm.memberships.toList();
      } else {
        members = await _roleRepository.getGroupMembers(
          groupId: group.id,
          requesterUid: uid,
          verifiedMembership: activeMembership.value,
        );
      }
    } else {
      members = await _roleRepository.getGroupMembers(
        groupId: group.id,
        requesterUid: uid,
        verifiedMembership: activeMembership.value,
      );
    }

    return members
        .where(
          (m) =>
              m.isActive &&
              m.userId != uid &&
              !m.role.isManager &&
              m.email != null &&
              m.email!.trim().isNotEmpty,
        )
        .toList();
  }

  Future<ManagerTransferResult> transferManagerRole({
    required String targetUserId,
  }) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'No active mess group selected.',
      );
    }

    final result = await _roleRepository.transferManagerRole(
      groupId: group.id,
      currentManagerUid: uid,
      targetUserId: targetUserId,
    );

    activeMembership.value = result.previousManagerMembership;
    if (result.updatedGroup != null) {
      activeGroup.value = result.updatedGroup;
      final index = userGroups.indexWhere(
        (g) => g.id == result.updatedGroup!.id,
      );
      if (index != -1) {
        userGroups[index] = result.updatedGroup!;
        userGroups.refresh();
      }
    }
    return result;
  }

  Future<List<MembershipModel>> fetchPendingMembershipRequests() async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) {
      return <MembershipModel>[];
    }
    return _roleRepository.getPendingMembershipRequests(
      groupId: group.id,
      managerUid: uid,
      verifiedMembership: activeMembership.value,
    );
  }

  Future<void> approveMembershipRequest(String targetUserId) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) return;
    await _roleRepository.approveMembershipRequest(
      groupId: group.id,
      managerUid: uid,
      targetUserId: targetUserId,
      verifiedMembership: activeMembership.value,
    );
    final updated = group.copyWith(memberCount: group.memberCount + 1);
    activeGroup.value = updated;
    final index = userGroups.indexWhere((g) => g.id == updated.id);
    if (index != -1) {
      userGroups[index] = updated;
      userGroups.refresh();
    }
  }

  Future<void> rejectMembershipRequest(String targetUserId) async {
    final group = activeGroup.value;
    final uid = currentUser.value?.uid;
    if (group == null || uid == null) return;
    await _roleRepository.rejectMembershipRequest(
      groupId: group.id,
      managerUid: uid,
      targetUserId: targetUserId,
      verifiedMembership: activeMembership.value,
    );
  }

  Future<MembershipModel> redeemInvitationForCurrentUser(
    String invitationCode,
  ) async {
    final profile = userProfile.value;
    if (!isAuthenticated || profile == null) {
      throw const RoleAuthorizationException(
        code: 'unauthenticated',
        message: 'Please sign in first.',
      );
    }

    final membership = await _roleRepository.redeemInvitationCode(
      rawCode: invitationCode,
      redeemingUser: profile,
    );

    final updatedProfile = profile.copyWith(
      activeGroupId: membership.groupId,
      groupIds: <String>{...profile.groupIds, membership.groupId}.toList(),
    );
    userProfile.value = updatedProfile;
    activeMembership.value = membership;

    if (membership.isActive) {
      await _bindGroupContextForUser(updatedProfile);
    } else {
      _watchMembership(membership.groupId, updatedProfile.uid);
    }
    return membership;
  }

  UserModel _fallbackProfile(AuthSessionUser sessionUser) {
    final now = DateTime.now();
    return UserModel(
      uid: sessionUser.uid,
      displayName: sessionUser.displayName,
      email: sessionUser.email,
      role: MemberRole.member,
      groupIds: const <String>[],
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isRegistering = true;
    try {
      final profile = await _repository.register(
        name: name,
        email: email,
        password: password,
      );
      _clearGroupState();
      userProfile.value = profile;
      currentUser.value = AuthSessionUser(
        uid: profile.uid,
        email: profile.email,
        displayName: profile.displayName,
      );
      isInitializing.value = false;
      return profile;
    } finally {
      _isRegistering = false;
    }
  }

  Future<GroupModel> registerAsManagerWithGroup({
    required String name,
    required String email,
    required String password,
    required String groupName,
  }) async {
    final trimmedGroup = groupName.trim();
    if (trimmedGroup.length < 2) {
      throw const RoleAuthorizationException(
        code: 'invalid-group-name',
        message: 'Mess group name must be at least 2 characters.',
      );
    }

    _isRegistering = true;
    try {
      final profile = await _repository.register(
        name: name,
        email: email,
        password: password,
      );

      GroupCreationResult created;
      try {
        created = await _groupRepository.createGroup(
          creator: profile,
          name: trimmedGroup,
          allowFounderCreation: true,
        );
      } catch (_) {
        await _repository.rollbackNewlyCreatedUser();
        _clearSessionState();
        rethrow;
      }

      final updatedProfile = profile.copyWith(
        activeGroupId: created.group.id,
        groupIds: <String>[created.group.id],
      );

      _clearGroupState();
      userProfile.value = updatedProfile;
      userGroups.assignAll(<GroupModel>[created.group]);
      activeGroup.value = created.group;
      activeMembership.value = created.founderMembership;
      activeGroupSettings.value = created.settings;
      currentUser.value = AuthSessionUser(
        uid: updatedProfile.uid,
        email: updatedProfile.email,
        displayName: updatedProfile.displayName,
      );
      _watchMembership(created.group.id, updatedProfile.uid);
      isInitializing.value = false;
      return created.group;
    } finally {
      _isRegistering = false;
    }
  }

  Future<MembershipModel> registerWithInvitation({
    required String name,
    required String email,
    required String password,
    required String invitationCode,
  }) async {
    if (!InvitationCodeSecurity.isValidFormat(invitationCode)) {
      throw const RoleAuthorizationException(
        code: 'invalid-invitation',
        message: 'Please enter a valid 4-digit invitation code.',
      );
    }

    _isRegistering = true;
    try {
      final profile = await _repository.register(
        name: name,
        email: email,
        password: password,
      );

      MembershipModel membership;
      try {
        membership = await _roleRepository.redeemInvitationCode(
          rawCode: invitationCode,
          redeemingUser: profile,
        );
      } catch (_) {
        await _repository.rollbackNewlyCreatedUser();
        _clearSessionState();
        rethrow;
      }

      final updatedProfile = profile.copyWith(
        activeGroupId: membership.groupId,
        groupIds: <String>[membership.groupId],
      );

      _clearGroupState();
      isResolvingSession.value = membership.isActive;
      userProfile.value = updatedProfile;
      activeMembership.value = membership;
      currentUser.value = AuthSessionUser(
        uid: updatedProfile.uid,
        email: updatedProfile.email,
        displayName: updatedProfile.displayName,
      );

      if (membership.isActive) {
        try {
          await _bindGroupContextForUser(updatedProfile);
        } finally {
          isResolvingSession.value = false;
        }
      } else {
        _watchMembership(membership.groupId, updatedProfile.uid);
      }

      isInitializing.value = false;
      return membership;
    } finally {
      _isRegistering = false;
      isResolvingSession.value = false;
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    _isSigningIn = true;
    isResolvingSession.value = true;
    try {
      final profile = await _repository.signIn(
        email: email,
        password: password,
      );
      _clearGroupState();
      userProfile.value = profile;
      currentUser.value = AuthSessionUser(
        uid: profile.uid,
        email: profile.email,
        displayName: profile.displayName,
      );
      await _bindGroupContextForUser(profile);
      isInitializing.value = false;
      return profile;
    } finally {
      _isSigningIn = false;
      isResolvingSession.value = false;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _repository.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _clearSessionState();
    _resetRegisteredFeatureControllers();
  }

  void _resetRegisteredFeatureControllers() {
    if (Get.isRegistered<LoginScreenController>()) {
      Get.find<LoginScreenController>().resetForm();
    }
    if (Get.isRegistered<HomeScreenController>()) {
      Get.find<HomeScreenController>().setTabIndex(0);
    }
    if (Get.isRegistered<DashboardScreenController>()) {
      Get.find<DashboardScreenController>().setMemberFilter(
        DashboardMemberFilter.all,
      );
    }
    if (Get.isRegistered<ExpenseScreenController>()) {
      final exp = Get.find<ExpenseScreenController>();
      exp.setSegment(0);
      exp.selectedCategoryFilter.value = null;
    }
    if (Get.isRegistered<PaymentScreenController>()) {
      Get.find<PaymentScreenController>().setMemberFilter(
        DepositMemberFilter.all,
      );
    }
    if (Get.isRegistered<ContributionHistoryController>()) {
      Get.find<ContributionHistoryController>().resetSessionState();
    }
    if (Get.isRegistered<MealEntryScreenController>()) {
      Get.find<MealEntryScreenController>().resetSessionState();
    }
    if (Get.isRegistered<MealHistoryReportController>()) {
      Get.find<MealHistoryReportController>().resetSessionState();
    }
    if (Get.isRegistered<NotesController>()) {
      Get.find<NotesController>().resetSessionState();
    }
    if (Get.isRegistered<InvitationsScreenController>()) {
      Get.find<InvitationsScreenController>().resetSessionState();
    }
    if (Get.isRegistered<MessViewModel>()) {
      Get.find<MessViewModel>().clearCaches();
    }
  }

  void _clearGroupState() {
    _membershipSubscription?.cancel();
    _membershipSubscription = null;
    _watchedMembershipKey = null;
    userGroups.assignAll(<GroupModel>[]);
    activeGroup.value = null;
    activeMembership.value = null;
    activeGroupSettings.value = null;
  }

  void _clearSessionState() {
    currentUser.value = null;
    userProfile.value = null;
    _clearGroupState();
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    _membershipSubscription?.cancel();
    super.onClose();
  }
}
