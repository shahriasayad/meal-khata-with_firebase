import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/app.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/remote/firebase/firebase_auth_error_mapper.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({AuthSessionUser? persistedUser, UserModel? persistedProfile})
    : _currentUser = persistedUser {
    if (persistedProfile != null) {
      profilesByUid[persistedProfile.uid] = persistedProfile;
    }
  }

  final StreamController<AuthSessionUser?> _controller =
      StreamController<AuthSessionUser?>.broadcast();

  final Map<String, String> _passwordsByEmail = <String, String>{};
  final Map<String, String> _uidByEmail = <String, String>{};
  final Map<String, UserModel> profilesByUid = <String, UserModel>{};
  final List<String> passwordResetEmailsSent = <String>[];

  AuthSessionUser? _currentUser;
  Object? nextError;
  int _uidCounter = 1;

  void seedAccount({
    required String uid,
    required String name,
    required String email,
    required String password,
    bool createProfile = true,
  }) {
    final normalized = email.trim().toLowerCase();
    _passwordsByEmail[normalized] = password;
    _uidByEmail[normalized] = uid;
    if (createProfile) {
      final now = DateTime.now();
      profilesByUid[uid] = UserModel(
        uid: uid,
        displayName: name,
        email: normalized,
        createdAt: now,
        updatedAt: now,
      );
    }
  }

  @override
  AuthSessionUser? get currentUser => _currentUser;

  @override
  Stream<AuthSessionUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();

    if (!normalizedEmail.contains('@')) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'invalid-email'),
      );
    }
    if (password.length < 6) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'weak-password'),
      );
    }
    if (_passwordsByEmail.containsKey(normalizedEmail)) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'email-already-in-use'),
      );
    }

    final uid = 'uid_${_uidCounter++}';
    _passwordsByEmail[normalizedEmail] = password;
    _uidByEmail[normalizedEmail] = uid;

    final session = AuthSessionUser(
      uid: uid,
      email: normalizedEmail,
      displayName: trimmedName,
    );
    _currentUser = session;
    _controller.add(session);

    final now = DateTime.now();
    final profile = UserModel(
      uid: uid,
      displayName: trimmedName,
      email: normalizedEmail,
      groupIds: const <String>[],
      createdAt: now,
      updatedAt: now,
    );
    profilesByUid[uid] = profile;
    return profile;
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    final normalizedEmail = email.trim().toLowerCase();

    if (!_passwordsByEmail.containsKey(normalizedEmail)) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'user-not-found'),
      );
    }
    if (_passwordsByEmail[normalizedEmail] != password) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'wrong-password'),
      );
    }

    final uid = _uidByEmail[normalizedEmail]!;
    final existingProfile = profilesByUid[uid];
    final session = AuthSessionUser(
      uid: uid,
      email: normalizedEmail,
      displayName: existingProfile?.displayName ?? '',
    );
    _currentUser = session;
    _controller.add(session);

    if (existingProfile != null) {
      return existingProfile;
    }

    final now = DateTime.now();
    final created = UserModel(
      uid: uid,
      displayName: normalizedEmail.split('@').first,
      email: normalizedEmail,
      createdAt: now,
      updatedAt: now,
    );
    profilesByUid[uid] = created;
    return created;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    _throwIfConfigured();
    final normalizedEmail = email.trim().toLowerCase();
    if (!_passwordsByEmail.containsKey(normalizedEmail)) {
      throw FirebaseAuthErrorMapper.map(
        FirebaseAuthException(code: 'user-not-found'),
      );
    }
    passwordResetEmailsSent.add(normalizedEmail);
  }

  @override
  Future<void> signOut() async {
    _throwIfConfigured();
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<UserModel?> getUserProfile(String uid) async {
    _throwIfConfigured();
    return profilesByUid[uid];
  }

  void _throwIfConfigured() {
    final err = nextError;
    if (err != null) {
      nextError = null;
      throw FirebaseAuthErrorMapper.map(err);
    }
  }

  void dispose() {
    _controller.close();
  }
}

Widget _buildTestableMessApp() {
  return MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(0.82)),
    child: const MessApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final Directory tempDir = await Directory.systemTemp.createTemp(
      'meal_khata_auth_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDown(() async {
    await EasyLoading.dismiss(animation: false);
    Get.reset();
  });

  group('FirebaseAuthErrorMapper', () {
    test('maps common Firebase Auth error codes to user-friendly messages', () {
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'invalid-email'),
        ).message,
        'Please enter a valid email address.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'wrong-password'),
        ).message,
        'Incorrect email or password. Please try again.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'invalid-credential'),
        ).message,
        'Incorrect email or password. Please try again.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'email-already-in-use'),
        ).message,
        'An account is already registered with this email.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'weak-password'),
        ).message,
        'Password is too weak. Use at least 6 characters.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'user-not-found'),
        ).message,
        'No account found with this email address.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          FirebaseAuthException(code: 'network-request-failed'),
        ).message,
        'Network error. Please check your internet connection and try again.',
      );
      expect(
        FirebaseAuthErrorMapper.map(
          const SocketException('No route to host'),
        ).code,
        'network-request-failed',
      );
    });
  });

  group('AuthViewModel & User Profile Lifecycle', () {
    test('registration creates Firestore UserModel with UID, no password, and no Manager role', () async {
      final repo = FakeAuthRepository();
      final authVm = AuthViewModel(repository: repo)..onInit();
      addTearDown(() {
        authVm.onClose();
        repo.dispose();
      });

      final profile = await authVm.register(
        name: 'Rahim Uddin',
        email: 'Rahim@Example.com',
        password: 'password123',
      );

      expect(authVm.isAuthenticated, isTrue);
      expect(profile.uid, isNotEmpty);
      expect(profile.displayName, 'Rahim Uddin');
      expect(profile.email, 'rahim@example.com');
      expect(profile.groupIds, isEmpty);

      final stored = repo.profilesByUid[profile.uid];
      expect(stored, isNotNull);
      final serialized = stored!.toFirestore();
      expect(serialized['uid'], profile.uid);
      expect(serialized['displayName'], 'Rahim Uddin');
      expect(serialized['email'], 'rahim@example.com');
      expect(serialized.containsKey('password'), isFalse);
      expect(serialized['role'], 'member');
      expect(authVm.isManager, isFalse);
      expect(authVm.isMember, isTrue);
    });

    test('persisted auth session restores authenticated state and profile on restart', () async {
      final now = DateTime.now();
      const persistedSession = AuthSessionUser(
        uid: 'uid_persisted',
        email: 'karim@example.com',
        displayName: 'Karim',
      );
      final persistedProfile = UserModel(
        uid: 'uid_persisted',
        displayName: 'Karim Ahmed',
        email: 'karim@example.com',
        createdAt: now,
        updatedAt: now,
      );

      final repo = FakeAuthRepository(
        persistedUser: persistedSession,
        persistedProfile: persistedProfile,
      );
      final authVm = AuthViewModel(repository: repo)..onInit();
      addTearDown(() {
        authVm.onClose();
        repo.dispose();
      });

      await Future<void>.delayed(Duration.zero);

      expect(authVm.isInitializing.value, isFalse);
      expect(authVm.isAuthenticated, isTrue);
      expect(authVm.displayName, 'Karim Ahmed');
      expect(authVm.email, 'karim@example.com');
    });

    test('logout clears auth session without wiping Hive local data', () async {
      final repo = FakeAuthRepository();
      repo.seedAccount(
        uid: 'uid_1',
        name: 'Nayeem',
        email: 'nayeem@example.com',
        password: 'password123',
      );

      final messVm = Get.put(MessViewModel());
      messVm.wipeAllData();
      messVm.addMember('Local Mess Member');
      expect(HiveService.instance.rawMembers.length, 1);

      final authVm = Get.put(AuthViewModel(repository: repo));
      addTearDown(repo.dispose);

      await authVm.signIn(
        email: 'nayeem@example.com',
        password: 'password123',
      );
      expect(authVm.isAuthenticated, isTrue);

      await authVm.signOut();
      expect(authVm.isAuthenticated, isFalse);
      expect(authVm.userProfile.value, isNull);
      expect(HiveService.instance.rawMembers.length, 1);
      expect(HiveService.instance.rawMembers.first.name, 'Local Mess Member');
    });
  });

  group('Authentication UI & Access Restrictions', () {
    testWidgets('blocks unauthenticated access, allows login, and returns to login on sign out', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = FakeAuthRepository();
      repo.seedAccount(
        uid: 'uid_mgr',
        name: 'Shahria',
        email: 'shahria@example.com',
        password: 'secretPassword',
      );
      addTearDown(repo.dispose);

      Get.put(AuthViewModel(repository: repo), permanent: true);

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      // Unauthenticated: Login screen shown, Dashboard hidden
      expect(find.text('Welcome to Meal Khata'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);

      // Wrong password shows mapped EasyLoading error and keeps user on LoginScreen
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'shahria@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'wrongPassword',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(
        find.text('Incorrect email or password. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Dashboard'), findsNothing);
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      // Correct password logs in and grants access to HomeScreen
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secretPassword',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Signed in successfully.'), findsOneWidget);
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Meals'), findsWidgets);
      expect(find.text('Menu'), findsWidgets);

      // Navigate to Menu -> Settings -> Sign Out
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Shahria'), findsOneWidget);
      expect(find.text('shahria@example.com'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign Out?'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Out'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Signed out successfully.'), findsOneWidget);
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      // Returned to LoginScreen and blocked from Dashboard
      expect(find.text('Welcome to Meal Khata'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);
    });

    testWidgets('registration screen creates account and enters application', (
      WidgetTester tester,
    ) async {
      final repo = FakeAuthRepository();
      addTearDown(repo.dispose);

      Get.put(AuthViewModel(repository: repo), permanent: true);

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Join Meal Khata'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Tanvir Hasan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'tanvir@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secure123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'secure123',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Account created successfully.'), findsOneWidget);
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsWidgets);
      expect(repo.profilesByUid.values.single.displayName, 'Tanvir Hasan');
      expect(repo.profilesByUid.values.single.email, 'tanvir@example.com');
    });

    testWidgets('forgot password screen sends reset email and shows confirmation', (
      WidgetTester tester,
    ) async {
      final repo = FakeAuthRepository();
      repo.seedAccount(
        uid: 'uid_reset',
        name: 'Arif',
        email: 'arif@example.com',
        password: 'password123',
      );
      addTearDown(repo.dispose);

      Get.put(AuthViewModel(repository: repo), permanent: true);

      await tester.pumpWidget(_buildTestableMessApp());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Forgot password?'));
      await tester.pumpAndSettle();

      expect(find.text('Forgot Password?'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'arif@example.com',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send Reset Link'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repo.passwordResetEmailsSent, contains('arif@example.com'));
      expect(
        find.text(
          'Password reset instructions have been sent to arif@example.com.',
        ),
        findsOneWidget,
      );
      await EasyLoading.dismiss(animation: false);
      await tester.pumpAndSettle();
    });
  });
}
