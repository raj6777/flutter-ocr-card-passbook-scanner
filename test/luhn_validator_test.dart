import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_card_passbook_scanner/parsers/luhn_validator.dart';

void main() {
  group('LuhnValidator', () {
    test('4111111111111111 should be valid', () {
      expect(LuhnValidator.isValidCard('4111111111111111'), isTrue);
    });

    test('4111111111111112 should be invalid', () {
      expect(LuhnValidator.isValidCard('4111111111111112'), isFalse);
    });

    test('4111 1111 1111 1111 should be valid (with spaces)', () {
      expect(LuhnValidator.isValidCard('4111 1111 1111 1111'), isTrue);
    });

    test('4111-1111-1111-1111 should be valid (with hyphens)', () {
      expect(LuhnValidator.isValidCard('4111-1111-1111-1111'), isTrue);
    });

    test('Empty string should be invalid', () {
      expect(LuhnValidator.isValidCard(''), isFalse);
    });

    test('Too short number should be invalid', () {
      expect(LuhnValidator.isValidCard('123456789012'), isFalse);
    });

    test('Non-digit characters should be invalid', () {
      expect(LuhnValidator.isValidCard('411111111111111A'), isFalse);
    });
  });
}
