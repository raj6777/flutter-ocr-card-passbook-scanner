import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../models/card_details.dart';

abstract class CardScannerState extends Equatable {
  const CardScannerState();

  @override
  List<Object?> get props => [];
}

class CardScannerInitial extends CardScannerState {}

class CardScannerLoading extends CardScannerState {}

class CardScannerSuccess extends CardScannerState {
  final CardDetails cardDetails;
  final File imageFile;
  final String rawText;

  const CardScannerSuccess({
    required this.cardDetails,
    required this.imageFile,
    required this.rawText,
  });

  @override
  List<Object?> get props => [cardDetails, imageFile, rawText];
}

class CardScannerError extends CardScannerState {
  final String message;
  final File? imageFile;

  const CardScannerError({
    required this.message,
    this.imageFile,
  });

  @override
  List<Object?> get props => [message, imageFile];
}
