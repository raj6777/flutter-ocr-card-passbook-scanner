class LuhnValidator {
  static bool isValidCard(String cardNumber) {
    // Remove spaces and hyphens
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');

    // Allow only digits
    if (!RegExp(r'^\d+$').hasMatch(cleanNumber)) {
      return false;
    }

    // Allow only 13 to 19 digit card numbers
    if (cleanNumber.length < 13 || cleanNumber.length > 19) {
      return false;
    }

    int sum = 0;
    bool shouldDouble = false;

    // Start from the right side
    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cleanNumber[i]);

      if (shouldDouble) {
        digit *= 2;
        // If doubled digit is greater than 9, subtract 9
        if (digit > 9) {
          digit -= 9;
        }
      }

      sum += digit;
      shouldDouble = !shouldDouble;
    }

    // Return true if sum % 10 == 0
    return sum % 10 == 0;
  }
}
