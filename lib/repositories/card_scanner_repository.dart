import 'dart:io';
import '../models/scan_result.dart';
import '../services/image_picker_service.dart';
import '../services/ocr_service.dart';

class CardScannerRepository {
  final ImagePickerService _imagePickerService;
  final OcrService _ocrService;

  CardScannerRepository({
    required ImagePickerService imagePickerService,
    required OcrService ocrService,
  })  : _imagePickerService = imagePickerService,
        _ocrService = ocrService;

  Future<ScanResult> scanFromCamera() async {
    final file = await _imagePickerService.pickFromCamera();
    if (file == null) {
      throw Exception('No image selected');
    }
    
    final rawText = await _ocrService.extractTextFromImage(file.path);
    return ScanResult(imageFile: file, rawText: rawText);
  }

  Future<ScanResult> scanFromGallery() async {
    final file = await _imagePickerService.pickFromGallery();
    if (file == null) {
      throw Exception('No image selected');
    }

    final rawText = await _ocrService.extractTextFromImage(file.path);
    return ScanResult(imageFile: file, rawText: rawText);
  }
}
