/// Mimo — Unit test: Auth validation.
/// Pure Dart validation logic — no Supabase dependency.
import 'package:flutter_test/flutter_test.dart';

bool isValidEmail(String? value) {
  if (value == null || value.isEmpty) return false;
  return value.contains('@') && value.contains('.');
}

bool isValidPassword(String? value) {
  if (value == null || value.isEmpty) return false;
  return value.length >= 6;
}

bool passwordsMatch(String? password, String? confirm) {
  if (password == null || confirm == null) return false;
  return password == confirm;
}

double passwordStrength(String password) {
  double strength = 0.0;
  if (password.length >= 6) strength += 0.3;
  if (password.length >= 8) strength += 0.2;
  if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.2;
  if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.2;
  if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.1;
  return strength.clamp(0.0, 1.0);
}

bool isValidNickname(String? value) {
  if (value == null || value.isEmpty) return false;
  return value.length >= 2 && value.length <= 30;
}

void main() {
  group('Auth Validation', () {
    test('email validation — valid', () {
      expect(isValidEmail('test@example.com'), isTrue);
    });

    test('email validation — empty', () {
      expect(isValidEmail(''), isFalse);
    });

    test('email validation — missing at sign', () {
      expect(isValidEmail('testexample.com'), isFalse);
    });

    test('email validation — null', () {
      expect(isValidEmail(null), isFalse);
    });

    test('password validation — valid (6+ chars)', () {
      expect(isValidPassword('password123'), isTrue);
    });

    test('password validation — too short', () {
      expect(isValidPassword('abc'), isFalse);
    });

    test('password validation — empty', () {
      expect(isValidPassword(''), isFalse);
    });

    test('password validation — null', () {
      expect(isValidPassword(null), isFalse);
    });

    test('passwords match — same', () {
      expect(passwordsMatch('secret123', 'secret123'), isTrue);
    });

    test('passwords match — different', () {
      expect(passwordsMatch('secret123', 'secret456'), isFalse);
    });

    test('passwords match — null', () {
      expect(passwordsMatch(null, 'secret123'), isFalse);
    });

    test('password strength — weak', () {
      expect(passwordStrength('abc'), lessThan(0.4));
    });

    test('password strength — strong', () {
      expect(passwordStrength('Str0ng!Pass'), greaterThanOrEqualTo(0.7));
    });

    test('nickname validation — valid', () {
      expect(isValidNickname('LittleBear'), isTrue);
    });

    test('nickname validation — too short', () {
      expect(isValidNickname('A'), isFalse);
    });

    test('nickname validation — too long', () {
      expect(isValidNickname('A' * 31), isFalse);
    });

    test('nickname validation — empty/null', () {
      expect(isValidNickname(''), isFalse);
      expect(isValidNickname(null), isFalse);
    });
  });
}
