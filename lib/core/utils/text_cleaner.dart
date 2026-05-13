class TextCleaner {
  static String normalizeOcrText(String rawText) {
    return rawText
        .replaceAll('\r', '\n')
        .replaceAll(RegExp('[Oo]'), '0')
        .replaceAll(RegExp('[Il|]'), '1')
        .replaceAll(RegExp(r'[^\S\n]+'), ' ')
        .trim();
  }

  static List<String> cleanLines(String rawText) {
    return rawText
        .split('\n')
        .map((line) => line.trim().replaceAll(RegExp(r'\s+'), ' '))
        .where((line) => line.isNotEmpty)
        .toList();
  }
}
