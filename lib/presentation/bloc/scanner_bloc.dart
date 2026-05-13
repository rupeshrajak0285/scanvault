import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/scanner_type.dart';
import '../../data/parsers/card_parser.dart';
import '../../data/parsers/passbook_parser.dart';
import '../../data/repositories/ocr_repository.dart';
import 'scanner_event.dart';
import 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  ScannerBloc(this._repository) : super(const ScannerInitial()) {
    on<ScanDocumentRequested>(_onScanDocumentRequested);
    on<ScannerResetRequested>((event, emit) => emit(const ScannerInitial()));
  }

  final OcrRepository _repository;

  Future<void> _onScanDocumentRequested(
    ScanDocumentRequested event,
    Emitter<ScannerState> emit,
  ) async {
    emit(ScannerLoading(imageFile: event.imageFile));

    try {
      final rawText = await _repository.scanText(event.imageFile);

      if (rawText.trim().isEmpty) {
        emit(
          ScannerFailure(
            message: 'No readable text found. Try a clearer image.',
            scannerType: event.scannerType,
            imageFile: event.imageFile,
            rawText: rawText,
          ),
        );
        return;
      }

      if (event.scannerType == ScannerType.card) {
        final details = CardParser.parseCard(rawText);

        if (!details.hasData) {
          emit(
            ScannerFailure(
              message: 'No valid card number or expiry date found.',
              scannerType: event.scannerType,
              imageFile: event.imageFile,
              rawText: rawText,
            ),
          );
          return;
        }

        emit(
          CardScanSuccess(
            details: details,
            imageFile: event.imageFile,
            rawText: rawText,
          ),
        );
        return;
      }

      final details = PassbookParser.parsePassbook(rawText);

      if (!details.hasData) {
        emit(
          ScannerFailure(
            message: 'No account details found in this document.',
            scannerType: event.scannerType,
            imageFile: event.imageFile,
            rawText: rawText,
          ),
        );
        return;
      }

      emit(
        PassbookScanSuccess(
          details: details,
          imageFile: event.imageFile,
          rawText: rawText,
        ),
      );
    } catch (_) {
      emit(
        ScannerFailure(
          message: 'Scan failed. Please try again.',
          scannerType: event.scannerType,
          imageFile: event.imageFile,
        ),
      );
    }
  }
}
