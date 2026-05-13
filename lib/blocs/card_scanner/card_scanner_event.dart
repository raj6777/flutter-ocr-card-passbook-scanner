import 'package:equatable/equatable.dart';

abstract class CardScannerEvent extends Equatable {
  const CardScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScanCardFromCamera extends CardScannerEvent {}

class ScanCardFromGallery extends CardScannerEvent {}

class ResetCardScanner extends CardScannerEvent {}
