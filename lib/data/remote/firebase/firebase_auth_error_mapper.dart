import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

class AppAuthException implements Exception {
  final String code;
  final String message;

  const AppAuthException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}

class FirebaseAuthErrorMapper {
  static AppAuthException map(Object error) {
    if (error is AppAuthException) {
      return error;
    }

    if (error is FirebaseAuthException) {
      final normalizedCode = error.code.trim().toLowerCase();
      return AppAuthException(
        code: normalizedCode,
        message: _messageForAuthCode(normalizedCode),
      );
    }

    if (error is FirebaseException) {
      final normalizedCode = error.code.trim().toLowerCase();
      return AppAuthException(
        code: normalizedCode,
        message: _messageForFirebaseCode(normalizedCode),
      );
    }

    if (error is SocketException || error is TimeoutException) {
      return const AppAuthException(
        code: 'network-request-failed',
        message:
            'Network error. Please check your internet connection and try again.',
      );
    }

    return const AppAuthException(
      code: 'unknown',
      message: 'Authentication failed. Please try again.',
    );
  }

  static String _messageForAuthCode(String code) {
    switch (code) {
      case 'invalid-email':
      case 'missing-email':
        return 'Please enter a valid email address.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid_login_credentials':
        return 'Incorrect email or password. Please try again.';
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'email-already-in-use':
        return 'An account is already registered with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is currently disabled.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  static String _messageForFirebaseCode(String code) {
    switch (code) {
      case 'unavailable':
      case 'deadline-exceeded':
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'permission-denied':
        return 'Access denied. Please check your permissions and try again.';
      default:
        return 'Unable to complete the request. Please try again.';
    }
  }

  FirebaseAuthErrorMapper._();
}
