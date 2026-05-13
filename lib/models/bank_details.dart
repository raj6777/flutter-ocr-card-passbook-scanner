import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final bool isValid;
  final String? errorMessage;

  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.isValid = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
        accountHolderName,
        accountNumber,
        ifscCode,
        isValid,
        errorMessage,
      ];
}
