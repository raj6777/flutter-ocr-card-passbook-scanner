import 'package:equatable/equatable.dart';

abstract class PassbookScannerEvent extends Equatable {
  const PassbookScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScanPassbookFromCamera extends PassbookScannerEvent {}

class ScanPassbookFromGallery extends PassbookScannerEvent {}

class ResetPassbookScanner extends PassbookScannerEvent {}
