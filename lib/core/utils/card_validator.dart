class CardValidator {
  static bool isValidCard(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 13 || digits.length > 19) {
      return false;
    }

    var sum = 0;
    var shouldDouble = false;

    for (var index = digits.length - 1; index >= 0; index--) {
      var digit = int.parse(digits[index]);

      if (shouldDouble) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }

      sum += digit;
      shouldDouble = !shouldDouble;
    }

    return sum % 10 == 0;
  }
}
