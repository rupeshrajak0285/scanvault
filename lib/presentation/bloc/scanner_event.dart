import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../core/constants/scanner_type.dart';

sealed class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScanDocumentRequested extends ScannerEvent {
  const ScanDocumentRequested({
    required this.imageFile,
    required this.scannerType,
  });

  final File imageFile;
  final ScannerType scannerType;

  @override
  List<Object?> get props => [imageFile.path, scannerType];
}

class ScannerResetRequested extends ScannerEvent {
  const ScannerResetRequested();
}
