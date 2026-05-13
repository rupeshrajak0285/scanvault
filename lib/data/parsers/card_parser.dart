import '../../core/utils/card_validator.dart';
import '../../core/utils/text_cleaner.dart';
import '../models/card_details.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    final cardNumber = _extractCardNumber(rawText);
    final expiryDate = _extractExpiryDate(rawText, cardNumber);
    final cardHolderName = _extractCardHolderName(rawText);

    return CardDetails(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cardHolderName: cardHolderName,
    );
  }

  static bool isValidCard(String cardNumber) {
    return CardValidator.isValidCard(cardNumber);
  }

  static String _extractCardNumber(String text) {
    final normalized = _normalizeCardNumberText(text);
    final candidates = RegExp(r'(?:\d[\s\-•·.]*){13,19}')
        .allMatches(normalized)
        .map((match) => match.group(0)!.replaceAll(RegExp(r'\D'), ''))
        .where((value) => value.length >= 13 && value.length <= 19)
        .toSet()
        .toList();

    candidates.sort((left, right) => right.length.compareTo(left.length));

    for (final candidate in candidates) {
      if (CardValidator.isValidCard(candidate)) {
        return candidate;
      }
    }

    return '';
  }

  static String _extractExpiryDate(String text, String cardNumber) {
    var normalized = _normalizeCardNumberText(text);

    if (cardNumber.isNotEmpty) {
      normalized = normalized.replaceAll(cardNumber, ' ');
      final grouped = cardNumber.replaceAllMapped(
        RegExp(r'.{1,4}'),
        (match) => '${match.group(0)} ',
      );
      normalized = normalized.replaceAll(grouped.trim(), ' ');
    }

    final labelledMatch = RegExp(
      r'\b(?:VALID|VAL1D)\s*(?:THRU|TILL|T1LL)|\b(?:EXP|EXPIRY|EXP1RY|EXPIRES)\b',
      caseSensitive: false,
    ).firstMatch(normalized);

    if (labelledMatch != null) {
      final afterLabel = normalized.substring(labelledMatch.end);
      final valueMatch = RegExp(
        r'\b(0[1-9]|1[0-2])\s*[/\-. ]?\s*(\d{2}|\d{4})\b',
      ).firstMatch(afterLabel);

      if (valueMatch != null) {
        final month = valueMatch.group(1)!;
        final year = valueMatch.group(2)!;
        return '$month/${year.substring(year.length - 2)}';
      }
    }

    final formattedMatch = RegExp(
      r'\b(0[1-9]|1[0-2])\s*[/\-.]\s*(\d{2}|\d{4})\b',
      caseSensitive: false,
    ).firstMatch(normalized);

    if (formattedMatch != null) {
      final month = formattedMatch.group(1)!;
      final year = formattedMatch.group(2)!;
      return '$month/${year.substring(year.length - 2)}';
    }

    final compactMatches = RegExp(
      r'\b(0[1-9]|1[0-2])(\d{2})\b',
    ).allMatches(normalized);

    for (final match in compactMatches) {
      final compact = '${match.group(1)}/${match.group(2)}';
      final matchStart = match.start;
      final around = normalized.substring(
        matchStart > 8 ? matchStart - 8 : 0,
        match.end + 8 < normalized.length ? match.end + 8 : normalized.length,
      );

      if (!RegExp(r'\d{6,}').hasMatch(around)) {
        return compact;
      }
    }

    return '';
  }

  static String _extractCardHolderName(String rawText) {
    final ignoreWords = RegExp(
      r'\b(VISA|MASTER|MASTERCARD|RUPAY|VALID|THRU|GOOD|CARD|DEBIT|CREDIT|BANK|EXP|EXPIRES|PLATINUM|CLASSIC|GOLD|SIGNATURE|ELECTRONIC|INTERNATIONAL|MONTH|YEAR|MEMBER|SINCE)\b',
      caseSensitive: false,
    );

    final possibleNames = <String>[];

    for (final line in TextCleaner.cleanLines(rawText)) {
      final cleaned = line.replaceAll(RegExp(r'[^A-Za-z\s]'), '').trim();
      final words = cleaned
          .split(RegExp(r'\s+'))
          .where((word) => word.length > 1);

      if (words.length >= 2 &&
          cleaned.length >= 5 &&
          !ignoreWords.hasMatch(cleaned) &&
          !RegExp(r'\d').hasMatch(line)) {
        possibleNames.add(cleaned.toUpperCase());
      }
    }

    if (possibleNames.isEmpty) {
      return '';
    }

    possibleNames.sort((left, right) => right.length.compareTo(left.length));
    return possibleNames.first;
  }

  static String _normalizeCardNumberText(String text) {
    return TextCleaner.normalizeOcrText(text)
        .replaceAll(RegExp('[Qq]'), '0')
        .replaceAll(RegExp('[Ss]'), '5')
        .replaceAll(RegExp('[Bb]'), '8')
        .replaceAll(RegExp('[Zz]'), '2')
        .replaceAll(RegExp('[Gg]'), '6')
        .replaceAll(RegExp(r'[^\dA-Za-z/\-.\s\n]'), ' ');
  }
}
