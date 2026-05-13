import 'package:flutter_test/flutter_test.dart';
import 'package:scanvault/data/parsers/card_parser.dart';

void main() {
  test('extracts card number, expiry, and holder name from noisy OCR text', () {
    const rawText = '''
    RUPAY PLATINUM
    4532 O151 1283 0366
    VALID THRU 12-29
    RUPESH RAJAK
    ''';

    final result = CardParser.parseCard(rawText);

    expect(result.cardNumber, '4532015112830366');
    expect(result.expiryDate, '12/29');
    expect(result.cardHolderName, 'RUPESH RAJAK');
    expect(result.maskedCardNumber, 'XXXX XXXX XXXX 0366');
  });

  test('ignores invalid card numbers', () {
    const rawText = '1234 5678 9012 3456 12/29';

    final result = CardParser.parseCard(rawText);

    expect(result.cardNumber, isEmpty);
    expect(result.expiryDate, '12/29');
  });

  test('extracts labelled expiry when OCR removes separator', () {
    const rawText = '''
    4532 0151 1283 0366
    VAL1D THRU 12 29
    RUPESH RAJAK
    ''';

    final result = CardParser.parseCard(rawText);

    expect(result.expiryDate, '12/29');
  });
}
