import 'dart:async';

import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../mess/home_screen/controller/home_screen_controller.dart';
import '../login_screen/controller/login_screen_controller.dart';

class AuthViewModel extends GetxController {
  AuthViewModel({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  final isInitializing = true.obs;
  final currentUser = Rxn<AuthSessionUser>();
  final userProfile = Rxn<UserModel>();

  StreamSubscription<AuthSessionUser?>? _authSubscription;
  bool _isRegistering = false;

  bool get isAuthenticated => currentUser.value != null;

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
          isInitializing.value = false;
          return;
        }

        isInitializing.value = false;
        await _loadProfileSilently(sessionUser);
      },
      onError: (_) {
        isInitializing.value = false;
      },
    );
  }

  Future<void> _loadProfileSilently(AuthSessionUser sessionUser) async {
    try {
      final profile = await _repository.getUserProfile(sessionUser.uid);
      if (currentUser.value?.uid != sessionUser.uid) {
        return;
      }
      if (profile != null) {
        userProfile.value = profile;
      } else {
        userProfile.value ??= _fallbackProfile(sessionUser);
      }
    } catch (_) {
      if (currentUser.value?.uid == sessionUser.uid) {
        userProfile.value ??= _fallbackProfile(sessionUser);
      }
    }
  }

  UserModel _fallbackProfile(AuthSessionUser sessionUser) {
    final now = DateTime.now();
    return UserModel(
      uid: sessionUser.uid,
      displayName: sessionUser.displayName,
      email: sessionUser.email,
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
    currentUser.value = AuthSessionUser(
      uid: profile.uid,
      email: profile.email,
      displayName: profile.displayName,
    );
    userProfile.value = profile;
    return profile;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _repository.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    currentUser.value = null;
    userProfile.value = null;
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
