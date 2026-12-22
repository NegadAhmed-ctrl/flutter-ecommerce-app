import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidators.validateEmail', () {
    test('rejects empty and invalid emails', () {
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('abc'), isNotNull);
      expect(AppValidators.validateEmail('abc@site'), isNotNull);
    });

    test('accepts a valid email', () {
      expect(AppValidators.validateEmail('user@example.com'), isNull);
    });
  });

  group('AppValidators.validateFullName', () {
    test('needs at least 3 characters', () {
      expect(AppValidators.validateFullName(''), isNotNull);
      expect(AppValidators.validateFullName('ab'), isNotNull);
      expect(AppValidators.validateFullName('  ab  '), isNotNull);
      expect(AppValidators.validateFullName('Ali'), isNull);
    });
  });

  group('AppValidators.validatePhoneNumber', () {
    test('accepts Egyptian mobile numbers only', () {
      expect(AppValidators.validatePhoneNumber('01012345678'), isNull);
      expect(AppValidators.validatePhoneNumber('01512345678'), isNull);
      expect(AppValidators.validatePhoneNumber('01812345678'), isNotNull);
      expect(AppValidators.validatePhoneNumber('0101234567'), isNotNull);
      expect(AppValidators.validatePhoneNumber(''), isNotNull);
    });
  });

  group('AppValidators.validatePassword', () {
    test('needs at least 8 characters', () {
      expect(AppValidators.validatePassword(''), isNotNull);
      expect(AppValidators.validatePassword('1234567'), isNotNull);
      expect(AppValidators.validatePassword('12345678'), isNull);
    });
  });
}
