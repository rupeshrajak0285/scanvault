import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  const BankDetails({
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
  });

  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;

  bool get hasData {
    return accountHolderName.isNotEmpty ||
        accountNumber.isNotEmpty ||
        ifscCode.isNotEmpty;
  }

  @override
  List<Object?> get props => [accountHolderName, accountNumber, ifscCode];
}
