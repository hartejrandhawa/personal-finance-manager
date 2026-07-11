import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../models/transaction.dart';
import '../services/ocr_service.dart';

/// ViewModel that coordinates OCR import.
///
/// Contract:
/// - Provide [expectedTexts] derived from app context (transaction/account).
/// - Start/stop an [OcrService] scan on the open camera.
/// - Expose [formattedData] to the UI for Validate Upload page.
class OcrImportViewModel extends ChangeNotifier {
  final OcrService _ocrService;

  OcrImportViewModel({OcrService? ocrService}) : _ocrService = ocrService ?? OcrService();

  /// Expected markers to confirm we are scanning the correct document.
  ///
  /// For receipts, this might be "TOTAL"; for statements, might be account last4.
  List<OcrExpectedText> expectedTexts = const [];

  OcrFormattedData? formattedData;
  String? lastRawText;
  bool isScanning = false;

  /// Parsed/working list of transactions that the user can edit on the
  /// Validate Upload page.
  List<TransactionModel> transactions = const [];

  StreamSubscription<OcrFormattedData>? _scanSub;

  void configureExpectedFromTransaction(TransactionModel template) {
    // Minimal reasonable defaults using transaction model.
    // You can expand this with account info and user bank templates.
    expectedTexts = const [
      OcrExpectedText('total'),
    ];
    notifyListeners();
  }

  Future<OcrFormattedData?> startScan(
    CameraController cameraController, {
    ValueChanged<String>? onText,
  }) async {
    if (isScanning) return null;

    isScanning = true;
    formattedData = null;
    lastRawText = null;
    notifyListeners();

    debugPrint('[OCR] ViewModel startScan called.');

    final completer = Completer<OcrFormattedData?>();

    final stream = _ocrService.scanUntilExpected(
      cameraController: cameraController,
      expected: expectedTexts,
      onText: onText,
    );

    _scanSub = stream.listen(
      (data) {
        formattedData = data;
        lastRawText = data.rawText;
        isScanning = false;
        debugPrint('[OCR] ViewModel scan completed.');
        notifyListeners();
        if (!completer.isCompleted) {
          completer.complete(data);
        }
      },
      onError: (error) {
        isScanning = false;
        debugPrint('[OCR] ViewModel scan error: $error');
        notifyListeners();
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      },
      onDone: () {
        isScanning = false;
        notifyListeners();
        if (!completer.isCompleted) {
          completer.complete(formattedData);
        }
      },
    );

    return completer.future;
  }

  Future<void> stopScan(CameraController cameraController) async {
    await _scanSub?.cancel();
    _scanSub = null;

    if (cameraController.value.isStreamingImages) {
      await cameraController.stopImageStream();
    }
    isScanning = false;
    notifyListeners();
  }

  void loadFromOcrResult({
    required int accountId,
    required OcrFormattedData data,
  }) {
    formattedData = data;
    lastRawText = data.rawText;

    // Placeholder parsing: create a single transaction shell from fields.
    final amount = double.tryParse(data.fields['total_amount'] ?? '') ?? 0.0;
    final name = data.fields['merchant_or_title'] ?? 'Scanned Receipt';

    transactions = [
      TransactionModel(
        accountId: accountId,
        transactionDate: DateTime.now(),
        transactionName: name,
        amount: amount,
        transactionType: TransactionType.debit,
        sourceType: TransactionSourceType.receipt,
        description: 'Imported via OCR',
      ),
    ];

    notifyListeners();
  }

  void updateTransaction(int index, TransactionModel updated) {
    if (index < 0 || index >= transactions.length) return;
    final next = [...transactions];
    next[index] = updated;
    transactions = next;
    notifyListeners();
  }

  Future<void> import() async {
    // TODO(repository): send `transactions` + `formattedData/lastRawText`
    // to persistence layer.
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }
}
