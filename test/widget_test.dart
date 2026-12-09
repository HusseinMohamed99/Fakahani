import 'package:fakahani/core/config/app_config.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ValidationManager.isValidEmail', () {
    test('accepts a well-formed email address', () {
      expect(ValidationManager.isValidEmail('user@example.com'), isTrue);
    });

    test('rejects addresses without a domain', () {
      expect(ValidationManager.isValidEmail('user@'), isFalse);
      expect(ValidationManager.isValidEmail('user'), isFalse);
    });

    test('rejects addresses with spaces', () {
      expect(ValidationManager.isValidEmail('us er@example.com'), isFalse);
    });
  });

  group('ValidationManager password helpers', () {
    test('hasMinLength requires at least 8 characters', () {
      expect(ValidationManager.hasMinLength('1234567'), isFalse);
      expect(ValidationManager.hasMinLength('12345678'), isTrue);
    });

    test('character class helpers detect their class', () {
      expect(ValidationManager.hasLowerCase('ABCd'), isTrue);
      expect(ValidationManager.hasUpperCase('abcD'), isTrue);
      expect(ValidationManager.hasNumber('abc1'), isTrue);
      expect(ValidationManager.hasSpecialCharacter('abc!'), isTrue);
      expect(ValidationManager.hasSpecialCharacter('abc1'), isFalse);
    });
  });

  group('AppConfig', () {
    test('PayPal is unconfigured without dart-define credentials', () {
      // CI runs tests without --dart-define secrets, so checkout must
      // report itself unconfigured instead of opening with empty keys.
      expect(AppConfig.hasPaypalCredentials, isFalse);
    });
  });
}
