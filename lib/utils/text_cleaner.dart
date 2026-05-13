class TextCleaner {
  /// Normalizes OCR text by removing extra whitespace and trimming.
  static String normalize(String text) {
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Fixes common OCR mistakes in numeric strings (e.g., O -> 0, I/l -> 1).
  static String cleanNumericString(String input) {
    return input
        .toUpperCase()
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll(RegExp(r'[^0-9]'), '');
  }

  /// Cleans alphanumeric strings like IFSC codes.
  static String cleanAlphanumeric(String input) {
    return input
        .toUpperCase()
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }
}
