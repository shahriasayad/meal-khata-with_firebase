import 'package:firebase_auth/firebase_auth.dart';

import '../models/membership_model.dart';
import '../models/user_model.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';

class AuthSessionUser {
  final String uid;
  final String email;
  final String displayName;

  const AuthSessionUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  factory AuthSessionUser.fromFirebaseUser(User user) {
    return AuthSessionUser(
      uid: user.uid,
      email: (user.email ?? '').trim(),
      displayName: (user.displayName ?? '').trim(),
    );
  }
}

class AuthRepository {
  AuthRepository({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  AuthSessionUser? get currentUser {
    if (!_firebaseService.isInitialized) {
      return null;
    }
    final user = _firebaseService.auth.currentUser;
    return user == null ? null : AuthSessionUser.fromFirebaseUser(user);
  }

  Stream<AuthSessionUser?> authStateChanges() {
    if (!_firebaseService.isInitialized) {
      return Stream<AuthSessionUser?>.value(null);
    }
    return _firebaseService.auth.authStateChanges().map(
      (user) => user == null ? null : AuthSessionUser.fromFirebaseUser(user),
    );
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    User? createdUser;
    try {
      final credential = await _firebaseService.auth
          .createUserWithEmailAndPassword(
            email: normalizedEmail,
            password: password,
          );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppAuthException(
          code: 'registration-failed',
          message: 'Unable to create user account. Please try again.',
        );
      }
      createdUser = firebaseUser;

      if (trimmedName.isNotEmpty) {
        await firebaseUser.updateDisplayName(trimmedName);
      }

      final now = DateTime.now();
      final profile = UserModel(
        uid: firebaseUser.uid,
        displayName: trimmedName,
        email: normalizedEmail,
        role: MemberRole.member,
        groupIds: const <String>[],
        createdAt: now,
        updatedAt: now,
      );

      await _firebaseService.typedUserDoc(firebaseUser.uid).set(profile);
      return profile;
    } catch (error) {
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
        try {
          await _firebaseService.auth.signOut();
        } catch (_) {}
      }
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    try {
      final credential = await _firebaseService.auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppAuthException(
          code: 'sign-in-failed',
          message: 'Unable to sign in. Please try again.',
        );
      }

      final sessionUser = AuthSessionUser.fromFirebaseUser(firebaseUser);
      return await ensureUserProfile(sessionUser);
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      await _firebaseService.auth.sendPasswordResetEmail(
        email: normalizedEmail,
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> signOut() async {
    if (!_firebaseService.isInitialized) {
      return;
    }
    try {
      await _firebaseService.auth.signOut();
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> rollbackNewlyCreatedUser() async {
    if (!_firebaseService.isInitialized) {
      return;
    }
    final user = _firebaseService.auth.currentUser;
    if (user != null) {
      try {
        await _firebaseService.userDoc(user.uid).delete();
      } catch (_) {}
      try {
        await user.delete();
        return;
      } catch (_) {}
    }
    try {
      await _firebaseService.auth.signOut();
    } catch (_) {}
  }

  Future<UserModel?> getUserProfile(String uid) async {
    if (!_firebaseService.isInitialized || uid.trim().isEmpty) {
      return null;
    }
    try {
      final snapshot = await _firebaseService.typedUserDoc(uid).get();
      return snapshot.data();
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<UserModel> ensureUserProfile(AuthSessionUser sessionUser) async {
    final existing = await getUserProfile(sessionUser.uid);
    if (existing != null) {
      return existing;
    }

    final now = DateTime.now();
    final fallbackName = sessionUser.displayName.isNotEmpty
        ? sessionUser.displayName
        : _deriveNameFromEmail(sessionUser.email);

    final created = UserModel(
      uid: sessionUser.uid,
      displayName: fallbackName,
      email: sessionUser.email.toLowerCase(),
      role: MemberRole.member,
      groupIds: const <String>[],
      createdAt: now,
      updatedAt: now,
    );

    await _firebaseService.typedUserDoc(sessionUser.uid).set(created);
    return created;
  }

  static String _deriveNameFromEmail(String email) {
    final atIndex = email.indexOf('@');
    if (atIndex <= 0) return 'User';
    return email.substring(0, atIndex);
  }
}
