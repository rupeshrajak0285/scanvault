import 'dart:io';

import 'package:flutter/material.dart';

class ImagePreview extends StatelessWidget {
  const ImagePreview({super.key, required this.imageFile});

  final File? imageFile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageFile == null
              ? Center(
                  child: Icon(
                    Icons.document_scanner_outlined,
                    size: 48,
                    color: scheme.onSurfaceVariant,
                  ),
                )
              : Image.file(imageFile!, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
