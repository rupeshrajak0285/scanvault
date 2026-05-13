import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrRepository {
  OcrRepository({TextRecognizer? textRecognizer})
    : _textRecognizer = textRecognizer ?? TextRecognizer();

  final TextRecognizer _textRecognizer;

  Future<String> scanText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    final lines = <String>[];

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final value = line.text.trim();
        if (value.isNotEmpty) {
          lines.add(value);
        }
      }
    }

    if (lines.isNotEmpty) {
      return lines.join('\n');
    }

    return recognizedText.text.trim();
  }

  Future<void> close() {
    return _textRecognizer.close();
  }
}
