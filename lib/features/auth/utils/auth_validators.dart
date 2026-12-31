import '../../../core/localization/locale_controller.dart';
import '../../../core/utils/invitation_code_security.dart';

class AuthValidators {
  static final RegExp _emailPattern = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
  );

  static String? validateName(String? value) {
    final l10n = LocaleController.currentL10n;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.validationNameRequired;
    }
    if (trimmed.length < 2) {
      return l10n.validationNameMinLength;
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final l10n = LocaleController.currentL10n;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.validationEmailRequired;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return l10n.validationEmailInvalid;
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final l10n = LocaleController.currentL10n;
    if (value == null || value.isEmpty) {
      return l10n.validationLoginPasswordRequired;
    }
    return null;
  }

  static String? validateRegistrationPassword(String? value) {
    final l10n = LocaleController.currentL10n;
    if (value == null || value.isEmpty) {
      return l10n.validationPasswordRequired;
    }
    if (value.length < 6) {
      return l10n.validationPasswordMinLength;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? password,
    String? confirmPassword,
  ) {
    final l10n = LocaleController.currentL10n;
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return l10n.validationConfirmPasswordRequired;
    }
    if (password != confirmPassword) {
      return l10n.validationPasswordsDoNotMatch;
    }
    return null;
  }

  static String? validateInvitationCode(String? value) {
    final l10n = LocaleController.currentL10n;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.validationInviteCodeRequired;
    }
    if (!InvitationCodeSecurity.isValidFormat(trimmed)) {
      return l10n.validationInviteCodeFormat;
    }
    return null;
  }

  AuthValidators._();
}
