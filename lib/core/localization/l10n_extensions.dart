import 'package:flutter/material.dart';

import '../../data/models/group_model.dart';
import '../../data/models/invitation_model.dart';
import '../../data/models/membership_model.dart';
import '../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../data/repositories/role_repository.dart';
import '../../l10n/app_localizations.dart';
import 'locale_controller.dart';

extension KhataL10nContext on BuildContext {
  /// Resolves [AppLocalizations] from the widget tree, falling back gracefully
  /// to [LocaleController.currentL10n] in isolated widget tests.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      LocaleController.currentL10n;

  Locale get khataLocale =>
      Localizations.maybeLocaleOf(this) ?? LocaleController.currentLocale;

  bool get isBangla => khataLocale.languageCode == 'bn';
}

extension MemberRoleL10n on MemberRole {
  String localizedLabel(AppLocalizations l10n) =>
      isManager ? l10n.roleManager : l10n.roleMember;
}

extension GroupStatusL10n on GroupStatus {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case GroupStatus.active:
        return l10n.statusActive;
      case GroupStatus.inactive:
        return l10n.statusInactive;
      case GroupStatus.archived:
        return l10n.statusArchived;
    }
  }
}

extension InvitationStatusL10n on InvitationStatus {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case InvitationStatus.active:
        return l10n.statusActive;
      case InvitationStatus.redeemed:
        return l10n.statusRedeemed;
      case InvitationStatus.expired:
        return l10n.statusExpired;
      case InvitationStatus.revoked:
        return l10n.statusRevoked;
    }
  }
}

/// Presentation-layer localization mappers for built-in categories,
/// Firebase/repository error codes, and sync errors. Never modifies stored data.
class KhataL10nMapper {
  static String categoryLabel(String rawCategory, AppLocalizations l10n) {
    switch (rawCategory.trim().toLowerCase()) {
      case 'groceries':
        return l10n.categoryGroceries;
      case 'gas':
        return l10n.categoryGas;
      case 'utilities':
        return l10n.categoryUtilities;
      case 'miscellaneous':
        return l10n.categoryMiscellaneous;
      default:
        return rawCategory;
    }
  }

  static String errorMessage(Object error, AppLocalizations l10n) {
    if (error is AppAuthException) {
      return _authErrorCode(error.code, l10n, fallback: error.message);
    }
    if (error is RoleAuthorizationException) {
      return _roleErrorCode(error.code, l10n, fallback: error.message);
    }
    return l10n.errRequestFailed;
  }

  static String _authErrorCode(
    String code,
    AppLocalizations l10n, {
    String? fallback,
  }) {
    switch (code.trim().toLowerCase()) {
      case 'invalid-email':
      case 'missing-email':
        return l10n.errInvalidEmail;
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid_login_credentials':
        return l10n.errWrongCredentials;
      case 'user-not-found':
        return l10n.errUserNotFound;
      case 'email-already-in-use':
        return l10n.errEmailInUse;
      case 'weak-password':
        return l10n.errWeakPassword;
      case 'network-request-failed':
      case 'unavailable':
      case 'deadline-exceeded':
        return l10n.errNetwork;
      case 'user-disabled':
        return l10n.errUserDisabled;
      case 'too-many-requests':
        return l10n.errTooManyRequests;
      case 'operation-not-allowed':
        return l10n.errOperationNotAllowed;
      case 'requires-recent-login':
        return l10n.errRequiresRecentLogin;
      case 'permission-denied':
        return l10n.errPermissionDenied;
      case 'registration-failed':
        return l10n.msgCreateAccountFailed;
      case 'sign-in-failed':
      case 'unknown':
        return l10n.errAuthUnknown;
      default:
        return (fallback != null && fallback.isNotEmpty)
            ? fallback
            : l10n.errRequestFailed;
    }
  }

  static String _roleErrorCode(
    String code,
    AppLocalizations l10n, {
    String? fallback,
  }) {
    switch (code.trim().toLowerCase()) {
      case 'unauthenticated':
        return l10n.errUnauthenticated;
      case 'no-active-group':
        return l10n.errNoActiveGroup;
      case 'firebase-unavailable':
        return l10n.errFirebaseUnavailable;
      case 'permission-denied':
        return l10n.errPermissionDenied;
      case 'already-member':
        return l10n.errAlreadyMember;
      case 'invalid-invitation':
        return l10n.errInvalidInvitation;
      case 'invitation-revoked':
        return l10n.errInvitationRevoked;
      case 'invitation-already-used':
        return l10n.errInvitationAlreadyUsed;
      case 'invitation-expired':
        return l10n.errInvitationExpired;
      case 'cannot-transfer-to-self':
        return l10n.errCannotTransferToSelf;
      case 'invalid-transfer':
        return l10n.errInvalidTransfer;
      case 'invalid-target':
        return l10n.errInvalidTarget;
      case 'already-manager':
        return l10n.errAlreadyManager;
      case 'unregistered-member':
        return l10n.errUnregisteredMember;
      case 'last-manager':
        return l10n.errLastManager;
      case 'cannot-remove-self':
      case 'cannot-delete-self':
        return l10n.errCannotRemoveSelf;
      case 'not-found':
        return l10n.errNotFound;
      case 'invalid-state':
        return l10n.errInvalidState;
      case 'already-redeemed':
        return l10n.errAlreadyRedeemed;
      case 'code-generation-failed':
        return l10n.errCodeGenerationFailed;
      case 'duplicate-member':
        return l10n.errDuplicateMember;
      case 'invalid-member':
        return l10n.errInvalidMember;
      case 'duplicate-category':
        return l10n.errDuplicateCategory;
      case 'invalid-category':
        return l10n.errInvalidCategory;
      case 'last-category':
        return l10n.errLastCategory;
      case 'invalid-group-name':
        return l10n.groupNameMinLengthError;
      case 'invalid-amount':
        return l10n.errInvalidAmount;
      case 'invalid-deposit':
        return l10n.errInvalidDeposit;
      case 'invalid-expense':
        return l10n.errInvalidExpense;
      case 'invalid-meal':
        return l10n.errInvalidMeal;
      case 'invalid-date':
      case 'invalid-expiration':
        return l10n.errInvalidDate;
      case 'migration-in-progress':
        return l10n.errMigrationInProgress;
      default:
        return (fallback != null && fallback.isNotEmpty)
            ? fallback
            : l10n.errRequestFailed;
    }
  }

  KhataL10nMapper._();
}
