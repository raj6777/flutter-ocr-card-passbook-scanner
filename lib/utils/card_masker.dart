class CardMasker {
  /// Masks the card number to the format: XXXX XXXX XXXX 1234
  static String maskCardNumber(String cardNumber) {
    // Remove any spaces or non-digit characters to normalize
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    
    if (digits.length < 4) {
      return cardNumber; // Not enough digits to mask effectively
    }

    final lastFour = digits.substring(digits.length - 4);
    return 'XXXX XXXX XXXX $lastFour';
  }
}
