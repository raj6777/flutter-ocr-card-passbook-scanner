import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/scan_result.dart';
import '../../parsers/passbook_parser.dart';
import '../../repositories/passbook_scanner_repository.dart';
import 'passbook_scanner_event.dart';
import 'passbook_scanner_state.dart';

class PassbookScannerBloc extends Bloc<PassbookScannerEvent, PassbookScannerState> {
  final PassbookScannerRepository _repository;
  String? _lastRawText;

  PassbookScannerBloc({required PassbookScannerRepository repository})
      : _repository = repository,
        super(PassbookScannerInitial()) {
    on<ScanPassbookFromCamera>(_onScanFromCamera);
    on<ScanPassbookFromGallery>(_onScanFromGallery);
    on<ResetPassbookScanner>(_onReset);
  }

  Future<void> _onScanFromCamera(
    ScanPassbookFromCamera event,
    Emitter<PassbookScannerState> emit,
  ) async {
    await _handleScan(() => _repository.scanFromCamera(), emit);
  }

  Future<void> _onScanFromGallery(
    ScanPassbookFromGallery event,
    Emitter<PassbookScannerState> emit,
  ) async {
    await _handleScan(() => _repository.scanFromGallery(), emit);
  }

  void _onReset(ResetPassbookScanner event, Emitter<PassbookScannerState> emit) {
    _lastRawText = null;
    emit(PassbookScannerInitial());
  }

  Future<void> _handleScan(
    Future<ScanResult> Function() scanAction,
    Emitter<PassbookScannerState> emit,
  ) async {
    emit(PassbookScannerLoading());
    try {
      final result = await scanAction();
      final File imageFile = result.imageFile;
      final String rawText = result.rawText;

      if (rawText.trim().isEmpty) {
        emit(PassbookScannerError(
          message: 'No text found',
          imageFile: imageFile,
        ));
        return;
      }

      if (_lastRawText != null && _lastRawText == rawText) {
        emit(PassbookScannerError(
          message: 'Duplicate scan detected. Same document already processed.',
          imageFile: imageFile,
        ));
        return;
      }

      final details = PassbookParser.parsePassbook(rawText);

      if (!details.isValid) {
        emit(PassbookScannerError(
          message: details.errorMessage ?? 'Unable to extract bank details',
          imageFile: imageFile,
        ));
        return;
      }

      _lastRawText = rawText;
      emit(PassbookScannerSuccess(
        bankDetails: details,
        imageFile: imageFile,
        rawText: rawText,
      ));
    } catch (e) {
      emit(PassbookScannerError(message: e.toString().replaceAll('Exception: ', '')));
    }
  }
}
