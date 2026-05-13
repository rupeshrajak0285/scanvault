import 'package:get_it/get_it.dart';

import '../data/repositories/ocr_repository.dart';
import '../presentation/bloc/scanner_bloc.dart';
import '../presentation/viewmodels/scanner_view_model.dart';

final locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton<OcrRepository>(OcrRepository.new);

  locator.registerFactory<ScannerBloc>(
    () => ScannerBloc(locator<OcrRepository>()),
  );

  locator.registerFactoryParam<ScannerViewModel, ScannerBloc, void>(
    (scannerBloc, _) => ScannerViewModel(scannerBloc: scannerBloc),
  );
}
