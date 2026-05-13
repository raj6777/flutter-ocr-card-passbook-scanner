import 'package:equatable/equatable.dart';

class CardDetails extends Equatable {
  final String? cardNumber;
  final String? maskedCardNumber;
  final String? expiryDate;
  final String? cardHolderName;
  final bool isValid;
  final String? errorMessage;

  const CardDetails({
    this.cardNumber,
    this.maskedCardNumber,
    this.expiryDate,
    this.cardHolderName,
    this.isValid = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
        cardNumber,
        maskedCardNumber,
        expiryDate,
        cardHolderName,
        isValid,
        errorMessage,
      ];
}
