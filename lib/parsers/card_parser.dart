import '../models/card_details.dart';
import '../utils/card_masker.dart';
import '../utils/text_cleaner.dart';
import 'luhn_validator.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    if (rawText.trim().isEmpty) {
      return const CardDetails(
        isValid: false,
        errorMessage: 'No text found',
      );
    }

    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    
    String? cardNumber;
    String? expiryDate;
    String? cardHolderName;

    // 1. Extract Card Number
    for (var line in lines) {
      // Clean OCR noise for numeric context
      String potentialNumber = line.toUpperCase()
          .replaceAll('O', '0')
          .replaceAll('I', '1')
          .replaceAll('L', '1')
          .replaceAll(RegExp(r'[^0-9]'), '');

      if (potentialNumber.length >= 13 && potentialNumber.length <= 19) {
        if (LuhnValidator.isValidCard(potentialNumber)) {
          cardNumber = potentialNumber;
          break;
        }
      }
    }

    // 2. Extract Expiry Date
    final expiryRegex = RegExp(r'\b(0[1-9]|1[0-2])[\/\-\s]?([0-9]{2})\b');
    for (var line in lines) {
      final match = expiryRegex.firstMatch(line);
      if (match != null) {
        expiryDate = '${match.group(1)}/${match.group(2)}';
        break;
      }
    }

    // 3. Extract Card Holder Name
    final forbiddenWords = [
      'VISA', 'MASTERCARD', 'RUPAY', 'DEBIT', 'CREDIT', 
      'VALID', 'THRU', 'BANK', 'CARD', 'PLATINUM', 'GOLD', 'CLASSIC'
    ];

    List<String> nameCandidates = [];
    for (var line in lines) {
      String upperLine = line.toUpperCase();
      
      // Must be uppercase alphabetic lines (allowing spaces)
      if (!RegExp(r'^[A-Z\s]+$').hasMatch(upperLine)) continue;

      // Filter out forbidden words
      bool containsForbidden = forbiddenWords.any((word) => upperLine.contains(word));
      if (containsForbidden) continue;

      // Clean extra spaces
      String cleanedName = TextCleaner.normalize(upperLine);
      if (cleanedName.isEmpty) continue;

      nameCandidates.add(cleanedName);
    }

    if (nameCandidates.isNotEmpty) {
      // Prefer lines with 2 or more words
      cardHolderName = nameCandidates.firstWhere(
        (name) => name.split(' ').length >= 2,
        orElse: () => nameCandidates.first,
      );
    }

    if (cardNumber == null) {
      return const CardDetails(
        isValid: false,
        errorMessage: 'No valid card number found',
      );
    }

    return CardDetails(
      cardNumber: cardNumber,
      maskedCardNumber: CardMasker.maskCardNumber(cardNumber),
      expiryDate: expiryDate,
      cardHolderName: cardHolderName,
      isValid: true,
    );
  }
}
