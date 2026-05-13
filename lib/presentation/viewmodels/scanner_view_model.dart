import 'dart:io';

import 'package:image_picker/image_picker.dart';

import '../../core/constants/scanner_type.dart';
import '../bloc/scanner_bloc.dart';
import '../bloc/scanner_event.dart';

class ScannerViewModel {
  ScannerViewModel({required ScannerBloc scannerBloc, ImagePicker? imagePicker})
    : _scannerBloc = scannerBloc,
      _imagePicker = imagePicker ?? ImagePicker();

  final ScannerBloc _scannerBloc;
  final ImagePicker _imagePicker;

  Future<void> scanFromCamera(ScannerType scannerType) async {
    await _pickAndScan(ImageSource.camera, scannerType);
  }

  Future<void> scanFromGallery(ScannerType scannerType) async {
    await _pickAndScan(ImageSource.gallery, scannerType);
  }

  Future<void> _pickAndScan(ImageSource source, ScannerType scannerType) async {
    final pickedImage = await _imagePicker.pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: 100,
      requestFullMetadata: false,
      maxWidth: 2400,
      maxHeight: 2400,
    );

    if (pickedImage == null) {
      return;
    }

    _scannerBloc.add(
      ScanDocumentRequested(
        imageFile: File(pickedImage.path),
        scannerType: scannerType,
      ),
    );
  }

  void reset() {
    _scannerBloc.add(const ScannerResetRequested());
  }
}
