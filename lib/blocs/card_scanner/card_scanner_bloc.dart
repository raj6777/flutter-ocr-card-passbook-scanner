import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/scan_result.dart';
import '../../parsers/card_parser.dart';
import '../../repositories/card_scanner_repository.dart';
import 'card_scanner_event.dart';
import 'card_scanner_state.dart';

class CardScannerBloc extends Bloc<CardScannerEvent, CardScannerState> {
  final CardScannerRepository _repository;
  String? _lastRawText;

  CardScannerBloc({required CardScannerRepository repository})
      : _repository = repository,
        super(CardScannerInitial()) {
    on<ScanCardFromCamera>(_onScanFromCamera);
    on<ScanCardFromGallery>(_onScanFromGallery);
    on<ResetCardScanner>(_onReset);
  }

  Future<void> _onScanFromCamera(
    ScanCardFromCamera event,
    Emitter<CardScannerState> emit,
  ) async {
    await _handleScan(() => _repository.scanFromCamera(), emit);
  }

  Future<void> _onScanFromGallery(
    ScanCardFromGallery event,
    Emitter<CardScannerState> emit,
  ) async {
    await _handleScan(() => _repository.scanFromGallery(), emit);
  }

  void _onReset(ResetCardScanner event, Emitter<CardScannerState> emit) {
    _lastRawText = null;
    emit(CardScannerInitial());
  }

  Future<void> _handleScan(
    Future<ScanResult> Function() scanAction,
    Emitter<CardScannerState> emit,
  ) async {
    emit(CardScannerLoading());
    try {
      final result = await scanAction();
      final File imageFile = result.imageFile;
      final String rawText = result.rawText;

      if (rawText.trim().isEmpty) {
        emit(CardScannerError(
          message: 'No text found',
          imageFile: imageFile,
        ));
        return;
      }

      if (_lastRawText != null && _lastRawText == rawText) {
        emit(CardScannerError(
          message: 'Duplicate scan detected. Same document already processed.',
          imageFile: imageFile,
        ));
        return;
      }

      final details = CardParser.parseCard(rawText);

      if (!details.isValid) {
        emit(CardScannerError(
          message: details.errorMessage ?? 'Unable to extract card details',
          imageFile: imageFile,
        ));
        return;
      }

      _lastRawText = rawText;
      emit(CardScannerSuccess(
        cardDetails: details,
        imageFile: imageFile,
        rawText: rawText,
      ));
    } catch (e) {
      emit(CardScannerError(message: e.toString().replaceAll('Exception: ', '')));
    }
  }
}
