# ScanVault

ScanVault is a Flutter OCR assignment app for scanning credit/debit cards and bank passbooks. It uses device image input, Google ML Kit OCR, manual parsing logic, BLoC state management, and an MVVM-style presentation layer.

## Features

- Scan a credit/debit card using camera
- Extract card number, expiry date, and holder name when available
- Validate card numbers with a manual Luhn implementation
- Mask card number in the UI
- Scan or upload a passbook/bank document
- Extract account holder name, account number, and IFSC code
- Show image preview, parsed result, loading state, and scan error states

## Architecture

- `core`: constants, theme, reusable utilities, validation
- `data`: OCR repository, parser logic, data models
- `presentation`: BLoC, screens, widgets, view models
- `dependency_injection`: GetIt registrations

Flow:

```text
Camera/Gallery Image
  -> ML Kit OCR
  -> Manual Parser
  -> ScannerBloc
  -> UI
```

## Libraries Used

- `flutter_bloc`: state management
- `equatable`: value equality for states and models
- `image_picker`: camera and gallery image selection
- `google_mlkit_text_recognition`: on-device OCR
- `get_it`: dependency injection

## Run Project

```bash
flutter pub get
flutter run
```

Android is the mandatory target for this assignment. Camera and image permissions are configured in `android/app/src/main/AndroidManifest.xml`.

For iOS, run on a physical iPhone when using Google ML Kit OCR. On Apple Silicon iOS simulators, Google ML Kit's native `MLImage` binary can fail to link because the available arm64 slice is built for physical iOS, not iOS Simulator.

## Run Tests

```bash
flutter test
```

Tests included:

- Card parser
- Passbook parser
- Luhn validation

## Assumptions

- OCR quality depends on image quality, lighting, and focus.
- IFSC follows the Indian IFSC pattern: four letters, zero, six alphanumeric characters.
- Account numbers are considered valid candidates when they contain 9 to 18 digits.
- Card parsing supports spaced, hyphenated, and compact OCR formats.
- OCR misreads like `O` vs `0` and `I` vs `1` are normalized where useful.

## What Was Skipped

- Backend/API integration, because the assignment explicitly disallows backend services.
- Parsing libraries, because all parsing logic must be implemented manually.
- Advanced image preprocessing, because the assignment time limit is 3 to 4 hours.
- iOS permission tuning, because Android is mandatory and iOS is optional.

## Interview Notes

The parser layer is intentionally independent from OCR and UI, so it can be unit tested and improved without touching camera or BLoC code. In production, accuracy could be improved with image preprocessing, repeated-frame scanning, confidence scoring, parser ranking, and bank/card-specific templates.
