import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../models/bank_details.dart';

abstract class PassbookScannerState extends Equatable {
  const PassbookScannerState();

  @override
  List<Object?> get props => [];
}

class PassbookScannerInitial extends PassbookScannerState {}

class PassbookScannerLoading extends PassbookScannerState {}

class PassbookScannerSuccess extends PassbookScannerState {
  final BankDetails bankDetails;
  final File imageFile;
  final String rawText;

  const PassbookScannerSuccess({
    required this.bankDetails,
    required this.imageFile,
    required this.rawText,
  });

  @override
  List<Object?> get props => [bankDetails, imageFile, rawText];
}

class PassbookScannerError extends PassbookScannerState {
  final String message;
  final File? imageFile;

  const PassbookScannerError({
    required this.message,
    this.imageFile,
  });

  @override
  List<Object?> get props => [message, imageFile];
}
