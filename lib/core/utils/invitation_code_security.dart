import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class InvitationCodeSecurity {
  static const String _alphabet = '0123456789';
  static const int codeLength = 4;

  static final Random _secureRandom = Random.secure();

  static String generateCode() {
    final buffer = StringBuffer();
    for (int i = 0; i < codeLength; i++) {
      final index = _secureRandom.nextInt(_alphabet.length);
      buffer.write(_alphabet[index]);
    }
    return buffer.toString();
  }

  static String normalize(String rawCode) {
    return rawCode
        .trim()
        .replaceAll('-', '')
        .replaceAll(' ', '');
  }

  static String formatForDisplay(String rawCode) {
    final normalized = normalize(rawCode);
    if (normalized.length != codeLength) {
      return rawCode.trim();
    }
    return normalized;
  }

  static bool isValidFormat(String rawCode) {
    final normalized = normalize(rawCode);
    if (normalized.length != codeLength) {
      return false;
    }
    for (int i = 0; i < normalized.length; i++) {
      if (!_alphabet.contains(normalized[i])) {
        return false;
      }
    }
    return true;
  }

  static String hashCodeValue(String rawCode) {
    final normalized = normalize(rawCode);
    final bytes = utf8.encode(normalized);
    return sha256.convert(bytes).toString();
  }

  static String buildCodeHint(String rawCode) {
    final normalized = normalize(rawCode);
    if (normalized.length != codeLength) {
      return '••••';
    }
    return '${normalized.substring(0, 2)}••';
  }

  InvitationCodeSecurity._();
}
