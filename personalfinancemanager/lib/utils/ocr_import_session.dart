import '../viewmodels/ocr_import_viewmodel.dart';

/// Temporary global session holder to pass the OCR import viewmodel between
/// pages without introducing a state management dependency yet.
///
/// TODO: Replace with Provider/Riverpod/GetIt once app architecture is ready.
class OcrImportSession {
  static final OcrImportViewModel viewModel = OcrImportViewModel();
}

