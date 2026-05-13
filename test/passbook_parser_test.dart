import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_card_passbook_scanner/parsers/passbook_parser.dart';

void main() {
  group('PassbookParser', () {
    test('Should parse a valid passbook successfully', () {
      const rawText = '''
STATE BANK OF INDIA
Account Holder Name: RAJ SHAH
Account Number: 123456789012
IFSC: SBIN0001234
Branch Ahmedabad
''';
      final details = PassbookParser.parsePassbook(rawText);

      expect(details.isValid, isTrue);
      expect(details.accountHolderName, 'RAJ SHAH');
      expect(details.accountNumber, '123456789012');
      expect(details.ifscCode, 'SBIN0001234');
    });

    test('Should extract IFSC correctly with noise', () {
      const rawText = 'IFSC CODE : HDFC 0005 678';
      final details = PassbookParser.parsePassbook('Account Number: 987654321012\n' + rawText);

      expect(details.ifscCode, 'HDFC0005678');
    });

    test('Should extract account number near A/C No label', () {
      const rawText = 'A/C No: 1234567890';
      final details = PassbookParser.parsePassbook(rawText);

      expect(details.accountNumber, '1234567890');
      expect(details.isValid, isTrue);
    });

    test('Should avoid phone numbers when selecting account number', () {
      const rawText = '''
Name: RAJ SHAH
Mobile: 9876543210
Acc No: 112233445566
''';
      final details = PassbookParser.parsePassbook(rawText);

      expect(details.accountNumber, '112233445566');
    });

    test('Should be valid even if IFSC is missing', () {
      const rawText = 'Account Number: 123456789012\nRAJ SHAH';
      final details = PassbookParser.parsePassbook(rawText);

      expect(details.isValid, isTrue);
      expect(details.accountNumber, '123456789012');
      expect(details.ifscCode, isNull);
    });

    test('Should return error for empty OCR text', () {
      final details = PassbookParser.parsePassbook('   ');

      expect(details.isValid, isFalse);
      expect(details.errorMessage, 'No text found');
    });

    test('Should handle OCR noise in account number', () {
      const rawText = 'Account Number: 123456789O12'; // O instead of 0
      final details = PassbookParser.parsePassbook(rawText);

      expect(details.accountNumber, '123456789012');
    });
  });
}
