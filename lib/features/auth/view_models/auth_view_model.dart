import 'dart:async';

import 'package:get/get.dart';

import '../../../core/permissions/role_permissions.dart';
import '../../../core/utils/app_easy_loading.dart';
import '../../../data/models/membership_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/role_repository.dart';
import '../../mess/home_screen/controller/home_screen_controller.dart';
import '../login_screen/controller/login_screen_controller.dart';

class AuthViewModel extends GetxController {
  AuthViewModel({
    AuthRepository? repository,
    RoleRepository? roleRepository,
  }) : _repository = repository ?? AuthRepository(),
       _roleRepository = roleRepository ?? RoleRepository();

  final AuthRepository _repository;
  final RoleRepository _roleRepository;

  final isInitializing = true.obs;
  final currentUser = Rxn<AuthSessionUser>();
  final userProfile = Rxn<UserModel>();
  final activeMembership = Rxn<MembershipModel>();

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
      activeMembership.value?.groupId ?? userProfile.value?.activeGroupId;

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
          userProfile.value = null;
          activeMembership.value = null;
          isInitializing.value = false;
          return;
        }

        isInitializing.value = false;
        await _loadProfileAndRoleSilently(sessionUser);
      },
      onError: (_) {
        isInitializing.value = false;
      },
    );
  }

  Future<void> _loadProfileAndRoleSilently(AuthSessionUser sessionUser) async {
    try {
      final profile = await _repository.getUserProfile(sessionUser.uid);
      if (currentUser.value?.uid != sessionUser.uid) {
        return;
      }
      final resolvedProfile = profile ?? _fallbackProfile(sessionUser);
      userProfile.value = resolvedProfile;

      final membership = await _roleRepository.resolveActiveMembershipForUser(
        resolvedProfile,
      );
      if (currentUser.value?.uid == sessionUser.uid) {
        activeMembership.value = membership;
      }
    } catch (_) {
      if (currentUser.value?.uid == sessionUser.uid) {
        userProfile.value ??= _fallbackProfile(sessionUser);
      }
    }
  }

  Future<void> refreshRoleContext() async {
    final session = currentUser.value;
    if (session == null) return;
    await _loadProfileAndRoleSilently(session);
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
      activeMembership.value = null;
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
    final membership = await _roleRepository.resolveActiveMembershipForUser(
      profile,
    );
    activeMembership.value = membership;
    userProfile.value = profile;
    currentUser.value = AuthSessionUser(
      uid: profile.uid,
      email: profile.email,
      displayName: profile.displayName,
    );
    return profile;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _repository.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    currentUser.value = null;
    userProfile.value = null;
    activeMembership.value = null;
    if (Get.isRegistered<LoginScreenController>()) {
      Get.find<LoginScreenController>().resetForm();
    }
    if (Get.isRegistered<HomeScreenController>()) {
      Get.find<HomeScreenController>().setTabIndex(0);
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
