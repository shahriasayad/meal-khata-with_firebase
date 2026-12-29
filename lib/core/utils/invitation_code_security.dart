import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class InvitationCodeSecurity {
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const int codeLength = 12;

  static final Random _secureRandom = Random.secure();

  static String generateCode() {
    final buffer = StringBuffer();
    for (int i = 0; i < codeLength; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write('-');
      }
      final index = _secureRandom.nextInt(_alphabet.length);
      buffer.write(_alphabet[index]);
    }
    return buffer.toString();
  }

  static String normalize(String rawCode) {
    return rawCode
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll(' ', '');
  }

  static String formatForDisplay(String rawCode) {
    final normalized = normalize(rawCode);
    if (normalized.length != codeLength) {
      return rawCode.trim().toUpperCase();
    }
    return '${normalized.substring(0, 4)}-'
        '${normalized.substring(4, 8)}-'
        '${normalized.substring(8, 12)}';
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
      return '••••-••••-••••';
    }
    return '${normalized.substring(0, 4)}-••••-${normalized.substring(8, 12)}';
  }

  InvitationCodeSecurity._();
}
