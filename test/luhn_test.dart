import 'package:flutter_test/flutter_test.dart';
import 'package:scanvault/core/utils/card_validator.dart';

void main() {
  test('validates card number using Luhn algorithm', () {
    expect(CardValidator.isValidCard('4532015112830366'), isTrue);
    expect(CardValidator.isValidCard('1234567890123456'), isFalse);
  });
}
