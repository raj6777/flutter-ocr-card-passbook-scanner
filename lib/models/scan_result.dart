import 'dart:io';

class ScanResult {
  final File imageFile;
  final String rawText;

  const ScanResult({
    required this.imageFile,
    required this.rawText,
  });
}
