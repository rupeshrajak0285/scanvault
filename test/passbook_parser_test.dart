import 'package:flutter_test/flutter_test.dart';
import 'package:scanvault/data/parsers/passbook_parser.dart';

void main() {
  test('extracts bank details from noisy passbook OCR text', () {
    const rawText = '''
    STATE BANK OF INDIA
    Account Holder: Rupesh Rajak
    CIF 998877665544
    Account Number 12345678901
    IFSC SBINOOO1234
    Branch Indore
    ''';

    final result = PassbookParser.parsePassbook(rawText);

    expect(result.accountHolderName, 'RUPESH RAJAK');
    expect(result.accountNumber, '12345678901');
    expect(result.ifscCode, 'SBIN0001234');
  });

  test('prefers account number over cif and phone numbers', () {
    const rawText = '''
    HDFC BANK
    Name - Priya Sharma
    Customer ID 887766554433
    Mobile 9876543210
    A/C No: 501OO123456789
    IFSC HDFC0004321
    ''';

    final result = PassbookParser.parsePassbook(rawText);

    expect(result.accountHolderName, 'PRIYA SHARMA');
    expect(result.accountNumber, '50100123456789');
    expect(result.ifscCode, 'HDFC0004321');
  });
}
