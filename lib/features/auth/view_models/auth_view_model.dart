import 'dart:async';

import 'package:get/get.dart';

import '../../../core/permissions/role_permissions.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../data/models/group_model.dart';
import '../../../data/models/membership_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/group_repository.dart';
import '../../../data/repositories/role_repository.dart';
import '../../mess/home_screen/controller/home_screen_controller.dart';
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
  final currentUser = Rxn<AuthSessionUser>();
  final userProfile = Rxn<UserModel>();
  final activeMembership = Rxn<MembershipModel>();
  final userGroups = <GroupModel>[].obs;
  final activeGroup = Rxn<GroupModel>();
  final activeGroupSettings = Rxn<GroupSettingsModel>();

  StreamSubscription<AuthSessionUser?>? _authSubscription;
  bool _isRegistering = false;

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

  String get roleLabel => isManager ? 'Manager' : 'Member';

  String? get activeGroupId =>
      activeGroup.value?.id ??
      activeMembership.value?.groupId ??
      userProfile.value?.activeGroupId;

  bool get hasActiveGroup => activeGroup.value != null;

  bool get hasMultipleGroups => userGroups.length > 1;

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
    String deniedMessage = 'Only Managers can perform this action.',
  }) {
    if (hasPermission(permission)) {
      return true;
    }
    unawaited(AppEasyLoading.showError(deniedMessage));
    return false;
  }

  String get displayName {
    final profileName = userProfile.value?.displayName.trim() ?? '';
    if (profileName.isNotEmpty) return profileName;
    final sessionName = currentUser.value?.displayName.trim() ?? '';
    if (sessionName.isNotEmpty) return sessionName;
    return 'Signed-in User';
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
        if (_isRegistering && sessionUser != null) {
          isInitializing.value = false;
          return;
        }

        currentUser.value = sessionUser;
        if (sessionUser == null) {
          _clearSessionState();
          isInitializing.value = false;
          return;
        }

        isInitializing.value = false;
        await _loadProfileRoleAndGroupSilently(sessionUser);
      },
      onError: (_) {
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
    final groups = await _groupRepository.getUserGroups(user: resolvedProfile);
    if (currentUser.value?.uid != resolvedProfile.uid) {
      return;
    }
    userGroups.assignAll(groups);

    if (groups.isEmpty) {
      activeGroup.value = null;
      activeGroupSettings.value = null;
      final fallbackMembership = await _roleRepository
          .resolveActiveMembershipForUser(resolvedProfile);
      if (currentUser.value?.uid == resolvedProfile.uid) {
        activeMembership.value = fallbackMembership;
      }
      return;
    }

    final preferredId = resolvedProfile.activeGroupId?.trim();
    final selectedGroup =
        groups.firstWhereOrNull((g) => g.id == preferredId) ?? groups.first;

    activeGroup.value = selectedGroup;

    final membership = await _roleRepository.getGroupMembership(
      groupId: selectedGroup.id,
      userId: resolvedProfile.uid,
    );
    final settings = await _groupRepository.getGroupSettings(
      groupId: selectedGroup.id,
      requesterUid: resolvedProfile.uid,
    );

    if (currentUser.value?.uid == resolvedProfile.uid) {
      activeMembership.value = membership;
      activeGroupSettings.value = settings;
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
    );

    if (currencySymbol != null && currencySymbol.trim().isNotEmpty) {
      final updatedSettings = await _groupRepository.updateGroupSettings(
        groupId: group.id,
        managerUid: uid,
        currencySymbol: currencySymbol,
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
    );

    userProfile.value = profile.copyWith(activeGroupId: groupId);
    activeGroup.value = group;
    activeMembership.value = membership;
    activeGroupSettings.value = settings;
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

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final profile = await _repository.signIn(
      email: email,
      password: password,
    );
    userProfile.value = profile;
    currentUser.value = AuthSessionUser(
      uid: profile.uid,
      email: profile.email,
      displayName: profile.displayName,
    );
    await _bindGroupContextForUser(profile);
    return profile;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _repository.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _clearSessionState();
    if (Get.isRegistered<LoginScreenController>()) {
      Get.find<LoginScreenController>().resetForm();
    }
    if (Get.isRegistered<HomeScreenController>()) {
      Get.find<HomeScreenController>().setTabIndex(0);
    }
  }

  void _clearGroupState() {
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
    super.onClose();
  }
}
