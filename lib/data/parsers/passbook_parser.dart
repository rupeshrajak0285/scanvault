import '../../core/utils/text_cleaner.dart';
import '../models/bank_details.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    final normalized = _normalizeForBankDocument(rawText);

    return BankDetails(
      accountHolderName: _extractName(rawText),
      accountNumber: _extractAccountNumber(normalized),
      ifscCode: _extractIfsc(normalized),
    );
  }

  static String _normalizeForBankDocument(String rawText) {
    return rawText
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'[^\S\n]+'), ' ')
        .toUpperCase()
        .trim();
  }

  static String _extractIfsc(String text) {
    final ifscMatches = RegExp(r'\b[A-Z]{4}[0O][A-Z0-9]{6}\b').allMatches(text);

    for (final match in ifscMatches) {
      final code = match.group(0)!.replaceRange(4, 5, '0');
      final branchCode = code.substring(5);

      if (RegExp(r'\d').hasMatch(branchCode)) {
        return '${code.substring(0, 5)}${branchCode.replaceAll('O', '0')}';
      }

      return code;
    }

    return '';
  }

  static String _extractAccountNumber(String text) {
    final keywordRegex = RegExp(
      r'(ACCOUNT\s*(NO|NUMBER)?|A/C\s*(NO)?|AC\s*(NO)?|ACC\s*(NO)?)[^\dA-Z]{0,25}([0-9OILSB][0-9OILSB \t-]{8,24})',
      caseSensitive: false,
    );

    for (final line in TextCleaner.cleanLines(text)) {
      final keywordMatch = keywordRegex.firstMatch(line);
      if (keywordMatch != null) {
        final account = _digitsOnly(
          keywordMatch.group(keywordMatch.groupCount)!,
        );
        if (_isPossibleAccountNumber(account)) {
          return account;
        }
      }
    }

    final candidates = <_AccountCandidate>[];

    for (final line in TextCleaner.cleanLines(text)) {
      if (_lineLooksLikeNonAccountNumber(line)) {
        continue;
      }

      for (final match in RegExp(
        r'\b[0-9OILSB][0-9OILSB \t-]{8,24}\b',
      ).allMatches(line)) {
        final value = _digitsOnly(match.group(0)!);
        if (_isPossibleAccountNumber(value)) {
          candidates.add(_AccountCandidate(value, _accountScore(line, value)));
        }
      }
    }

    if (candidates.isEmpty) {
      return '';
    }

    candidates.sort((left, right) {
      final score = right.score.compareTo(left.score);
      if (score != 0) {
        return score;
      }
      return right.value.length.compareTo(left.value.length);
    });

    return candidates.first.value;
  }

  static String _extractName(String rawText) {
    final nameLabel = RegExp(
      r'(NAME|CUSTOMER NAME|ACCOUNT HOLDER|A/C HOLDER|HOLDER NAME)[ \t]*[:\-]?[ \t]*([A-Z][A-Z \t.]{4,})',
      caseSensitive: false,
    ).firstMatch(rawText.toUpperCase());

    if (nameLabel != null) {
      return _sanitizeName(nameLabel.group(2)!);
    }

    final ignored = RegExp(
      r'\b(BANK|BRANCH|IFSC|ACCOUNT|PASSBOOK|SAVINGS|CURRENT|ADDRESS|PHONE|MOBILE|CUSTOMER|CIF)\b',
      caseSensitive: false,
    );

    for (final line in TextCleaner.cleanLines(rawText)) {
      final candidate = _sanitizeName(line);
      final words = candidate
          .split(RegExp(r'\s+'))
          .where((word) => word.length > 1);

      if (words.length >= 2 &&
          candidate.length >= 5 &&
          !RegExp(r'\d').hasMatch(line) &&
          !ignored.hasMatch(candidate)) {
        return candidate;
      }
    }

    return '';
  }

  static bool _isPossibleAccountNumber(String value) {
    if (value.length < 9 || value.length > 18) {
      return false;
    }

    if (RegExp(r'^0+$').hasMatch(value)) {
      return false;
    }

    return true;
  }

  static String _digitsOnly(String value) {
    return value
        .replaceAll(RegExp('[Oo]'), '0')
        .replaceAll(RegExp(r'[Il|]'), '1')
        .replaceAll(RegExp('[Ss]'), '5')
        .replaceAll(RegExp('[Bb]'), '8')
        .replaceAll(RegExp(r'\D'), '');
  }

  static String _sanitizeName(String value) {
    return value
        .replaceAll(RegExp(r'[^A-Za-z\s.]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toUpperCase();
  }

  static bool _lineLooksLikeNonAccountNumber(String line) {
    return RegExp(
      r'\b(CIF|CUSTOMER\s*ID|MOBILE|PHONE|CONTACT|AADHAAR|PAN|PIN|MICR|BRANCH|IFSC|DATE|DOB)\b',
      caseSensitive: false,
    ).hasMatch(line);
  }

  static int _accountScore(String line, String value) {
    var score = value.length;

    if (RegExp(
      r'\b(ACCOUNT|A/C|ACC|AC\s*NO)\b',
      caseSensitive: false,
    ).hasMatch(line)) {
      score += 100;
    }

    if (RegExp(
      r'\b(SB|SAVINGS|CURRENT)\b',
      caseSensitive: false,
    ).hasMatch(line)) {
      score += 10;
    }

    return score;
  }
}

class _AccountCandidate {
  const _AccountCandidate(this.value, this.score);

  final String value;
  final int score;
}
