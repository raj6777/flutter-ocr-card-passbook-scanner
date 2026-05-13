import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_card_passbook_scanner/parsers/card_parser.dart';

void main() {
  group('CardParser', () {
    test('Should parse a valid card successfully', () {
      const rawText = '''
ABC BANK
VISA DEBIT CARD
4111 1111 1111 1111
VALID THRU 12/25
RAJ SHAH
''';
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isTrue);
      expect(details.cardNumber, '4111111111111111');
      expect(details.maskedCardNumber, 'XXXX XXXX XXXX 1111');
      expect(details.expiryDate, '12/25');
      expect(details.cardHolderName, 'RAJ SHAH');
    });

    test('Should return invalid for an invalid Luhn card number', () {
      const rawText = '4111 1111 1111 1112\n12/25';
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isFalse);
      expect(details.errorMessage, 'No valid card number found');
    });

    test('Should handle expiry format 1225 correctly', () {
      const rawText = '4111 1111 1111 1111\nEXP 1225';
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isTrue);
      expect(details.expiryDate, '12/25');
    });

    test('Should handle expiry format 12-25 correctly', () {
      const rawText = '4111 1111 1111 1111\nVALID 12-25';
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isTrue);
      expect(details.expiryDate, '12/25');
    });

    test('Should return error for empty OCR text', () {
      final details = CardParser.parseCard('   ');

      expect(details.isValid, isFalse);
      expect(details.errorMessage, 'No text found');
    });

    test('Should handle card number with OCR noise (O instead of 0)', () {
      const rawText = '4111 1111 1111 111O'; // Ending with 'O'
      // Note: 4111111111111110 is valid according to Luhn
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isTrue);
      expect(details.cardNumber, '4111111111111110');
    });

    test('Should return null card holder name if only forbidden words exist', () {
      const rawText = '4111 1111 1111 1111\nVISA DEBIT\nPLATINUM CARD';
      final details = CardParser.parseCard(rawText);

      expect(details.isValid, isTrue);
      expect(details.cardHolderName, isNull);
    });
  });
}
