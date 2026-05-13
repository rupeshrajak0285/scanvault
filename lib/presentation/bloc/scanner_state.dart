import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../core/constants/scanner_type.dart';
import '../../data/models/bank_details.dart';
import '../../data/models/card_details.dart';

sealed class ScannerState extends Equatable {
  const ScannerState({this.imageFile, this.rawText = ''});

  final File? imageFile;
  final String rawText;

  @override
  List<Object?> get props => [imageFile?.path, rawText];
}

class ScannerInitial extends ScannerState {
  const ScannerInitial();
}

class ScannerLoading extends ScannerState {
  const ScannerLoading({required super.imageFile});
}

class CardScanSuccess extends ScannerState {
  const CardScanSuccess({
    required this.details,
    required super.imageFile,
    required super.rawText,
  });

  final CardDetails details;

  @override
  List<Object?> get props => [details, imageFile?.path, rawText];
}

class PassbookScanSuccess extends ScannerState {
  const PassbookScanSuccess({
    required this.details,
    required super.imageFile,
    required super.rawText,
  });

  final BankDetails details;

  @override
  List<Object?> get props => [details, imageFile?.path, rawText];
}

class ScannerFailure extends ScannerState {
  const ScannerFailure({
    required this.message,
    required this.scannerType,
    super.imageFile,
    super.rawText,
  });

  final String message;
  final ScannerType scannerType;

  @override
  List<Object?> get props => [message, scannerType, imageFile?.path, rawText];
}
