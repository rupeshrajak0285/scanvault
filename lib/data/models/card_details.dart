import 'package:equatable/equatable.dart';

class CardDetails extends Equatable {
  const CardDetails({
    required this.cardNumber,
    required this.expiryDate,
    required this.cardHolderName,
  });

  final String cardNumber;
  final String expiryDate;
  final String cardHolderName;

  bool get hasData => cardNumber.isNotEmpty || expiryDate.isNotEmpty;

  String get maskedCardNumber {
    if (cardNumber.length < 4) {
      return '';
    }

    final lastFour = cardNumber.substring(cardNumber.length - 4);
    return 'XXXX XXXX XXXX $lastFour';
  }

  @override
  List<Object?> get props => [cardNumber, expiryDate, cardHolderName];
}
