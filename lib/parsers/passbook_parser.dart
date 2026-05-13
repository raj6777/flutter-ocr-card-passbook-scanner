import '../models/bank_details.dart';
import '../utils/text_cleaner.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    if (rawText.trim().isEmpty) {
      return const BankDetails(
        isValid: false,
        errorMessage: 'No text found',
      );
    }

    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    String? accountHolderName;
    String? accountNumber;
    String? ifscCode;

    // 1. Extract IFSC Code
    final ifscRegex = RegExp(r'[A-Z]{4}0[A-Z0-9]{6}');
    for (var line in lines) {
      final match = ifscRegex.firstMatch(line.toUpperCase().replaceAll(RegExp(r'\s+'), ''));
      if (match != null) {
        ifscCode = match.group(0);
        break;
      }
    }

    // 2. Extract Account Number
    final accLabels = [
      'ACCOUNT NO',
      'ACCOUNT NUMBER',
      'A/C NO',
      'AC NO',
      'ACC NO',
      'SAVINGS ACCOUNT'
    ];

    // First pass: Label-based extraction
    for (int i = 0; i < lines.length; i++) {
      final upperLine = lines[i].toUpperCase();
      bool foundLabel = accLabels.any((label) => upperLine.contains(label));

      if (foundLabel) {
        // Try current line
        String cleaned = _extractAccountCandidate(lines[i]);
        if (cleaned.isNotEmpty && cleaned.length >= 9 && cleaned.length <= 18) {
          accountNumber = cleaned;
          break;
        }
        // Try next line if available
        if (i + 1 < lines.length) {
          cleaned = _extractAccountCandidate(lines[i + 1]);
          if (cleaned.isNotEmpty && cleaned.length >= 9 && cleaned.length <= 18) {
            accountNumber = cleaned;
            break;
          }
        }
      }
    }

    // Second pass: Best numeric candidate (9-18 digits) if not found yet
    if (accountNumber == null) {
      for (var line in lines) {
        String cleaned = _extractAccountCandidate(line);
        if (cleaned.isNotEmpty && cleaned.length >= 9 && cleaned.length <= 18) {
          // Basic heuristic: avoid typical 10-digit phone numbers starting with 6-9
          if (cleaned.length == 10 && RegExp(r'^[6-9]').hasMatch(cleaned)) {
            continue;
          }
          accountNumber = cleaned;
          break;
        }
      }
    }

    // 3. Extract Account Holder Name
    final nameLabels = [
      'ACCOUNT HOLDER NAME',
      'ACCOUNT HOLDER',
      'CUSTOMER NAME',
      'Customer Name',
      'HOLDER NAME',
      'NAME'
    ];
    final nameExclusions = [
      'BANK', 'BRANCH', 'IFSC', 'MICR', 'ACCOUNT', 'CUSTOMER ID',
      'ADDRESS', 'NOMINEE', 'SAVINGS', 'PASSBOOK'
    ];

    // First pass: Label-based name
    for (int i = 0; i < lines.length; i++) {
      final upperLine = lines[i].toUpperCase();
      String? matchedLabel;
      for (var label in nameLabels) {
        if (upperLine.startsWith(label)) {
          matchedLabel = label;
          break;
        }
      }

      if (matchedLabel != null) {
        String afterLabel = lines[i].substring(lines[i].toUpperCase().indexOf(matchedLabel) + matchedLabel.length)
            .replaceAll(RegExp(r'^[:\-\s]+'), '').trim();
        
        if (afterLabel.isNotEmpty && afterLabel.split(' ').length >= 2) {
          accountHolderName = afterLabel;
          break;
        } else if (i + 1 < lines.length) {
          String nextLine = lines[i + 1].trim();
          if (nextLine.isNotEmpty && nextLine.split(' ').length >= 2 && !nameExclusions.any((exc) => nextLine.toUpperCase().contains(exc))) {
            accountHolderName = nextLine;
            break;
          }
        }
      }
    }

    // Second pass: Fallback to uppercase line with 2+ words
    if (accountHolderName == null) {
      for (var line in lines) {
        String upperLine = line.toUpperCase();
        if (RegExp(r'^[A-Z\s]+$').hasMatch(upperLine)) {
          if (nameExclusions.any((exc) => upperLine.contains(exc))) continue;
          
          List<String> words = TextCleaner.normalize(upperLine).split(' ');
          if (words.length >= 2) {
            accountHolderName = TextCleaner.normalize(line);
            break;
          }
        }
      }
    }

    if (accountNumber == null) {
      return const BankDetails(
        isValid: false,
        errorMessage: 'Account number not found',
      );
    }

    return BankDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
      isValid: true,
    );
  }

  static String _extractAccountCandidate(String input) {
    // Clean OCR noise O->0, I/l->1
    String cleaned = input.toUpperCase()
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned;
  }
}
