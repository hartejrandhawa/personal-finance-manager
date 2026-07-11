import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

import '../utils/mlkit_adapter.dart';

class OcrExpectedText {
  final String pattern;
  final bool caseSensitive;

  const OcrExpectedText(this.pattern, {this.caseSensitive = false});

  bool matches(String fullText) {
    final haystack = caseSensitive ? fullText : fullText.toLowerCase();
    final needle = caseSensitive ? pattern : pattern.toLowerCase();
    return haystack.contains(needle);
  }
}

class OcrFormattedData {
  final String rawText;
  final DateTime scannedAt;
  final Map<String, String> fields;

  const OcrFormattedData({
    required this.rawText,
    required this.scannedAt,
    required this.fields,
  });
}

/// Service that listens to the camera image stream and runs OCR until an
/// expected marker is found. Once found, it emits formatted data.
class OcrService {
  final MlkitAdapter _adapter;

  bool _isProcessing = false;
  DateTime? _lastScan;
  int _scanCount = 0;

  OcrService({MlkitAdapter? adapter}) : _adapter = adapter ?? MlkitAdapter();

  /// Starts listening to [cameraController]'s image stream.
  ///
  /// - [expected] are markers that must appear in OCR text.
  /// - [throttle] reduces OCR frequency to avoid overheating.
  /// - Emits a single [OcrFormattedData] then stops the stream.
  Stream<OcrFormattedData> scanUntilExpected({
    required CameraController cameraController,
    required List<OcrExpectedText> expected,
    Duration throttle = const Duration(milliseconds: 800),
    ValueChanged<String>? onText,
  }) async* {
    final controller = StreamController<OcrFormattedData>();

    debugPrint('[OCR] scanUntilExpected started. expected=${expected.map((e) => e.pattern).toList()}');

    void onImage(CameraImage image) async {
      if (_isProcessing) return;
      final now = DateTime.now();
      if (_lastScan != null && now.difference(_lastScan!) < throttle) return;

      _isProcessing = true;
      _lastScan = now;
      _scanCount += 1;
      if (_scanCount == 1 || _scanCount % 10 == 0) {
        debugPrint('[OCR] frame #$_scanCount ${image.width}x${image.height} format=${image.format.group}');
      }

      try {
        final prepared = _prepareInputImageBytes(image);
        if (prepared == null) {
          if (_scanCount == 1 || _scanCount % 10 == 0) {
            debugPrint('[OCR] unsupported image format: ${image.format.group}');
          }
          return;
        }

        final rotation = _rotationFromCamera(cameraController.description);

        final text = await _adapter.recognizeTextFromBytes(
          bytes: prepared.bytes,
          width: image.width,
          height: image.height,
          rotation: rotation,
          format: prepared.format,
          bytesPerRow: prepared.bytesPerRow,
        );

        if (text.isNotEmpty && (_scanCount == 1 || _scanCount % 5 == 0)) {
          debugPrint('[OCR] text length=${text.length}');
        }
        onText?.call(text);

        final matched = expected.isEmpty || expected.every((e) => e.matches(text));
        if (!matched) return;

        debugPrint('[OCR] expected text matched.');
        final formatted = _format(text);
        controller.add(formatted);
        await cameraController.stopImageStream();
        await controller.close();
      } catch (e) {
        debugPrint('[OCR] scan error: $e');
        // Ignore frame failures; keep scanning.
      } finally {
        _isProcessing = false;
      }
    }

    await cameraController.startImageStream(onImage);

    yield* controller.stream;
  }

  _PreparedImage? _prepareInputImageBytes(CameraImage image) {
    if (image.format.group == ImageFormatGroup.yuv420) {
      final nv21 = _convertYuv420ToNv21(image);
      return _PreparedImage(
        bytes: nv21,
        format: InputImageFormat.nv21,
        bytesPerRow: image.width,
      );
    }

    if (image.format.group == ImageFormatGroup.nv21) {
      final plane = image.planes.first;
      return _PreparedImage(
        bytes: plane.bytes,
        format: InputImageFormat.nv21,
        bytesPerRow: plane.bytesPerRow,
      );
    }

    if (image.format.group == ImageFormatGroup.bgra8888) {
      final plane = image.planes.first;
      return _PreparedImage(
        bytes: plane.bytes,
        format: InputImageFormat.bgra8888,
        bytesPerRow: plane.bytesPerRow,
      );
    }

    return null;
  }

  Uint8List _convertYuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final yRowStride = yPlane.bytesPerRow;
    final uvRowStride = uPlane.bytesPerRow;
    final uvPixelStride = uPlane.bytesPerPixel ?? 1;

    final nv21 = Uint8List(width * height + (width * height ~/ 2));

    int index = 0;
    for (int y = 0; y < height; y++) {
      final yRowStart = yRowStride * y;
      for (int x = 0; x < width; x++) {
        nv21[index++] = yPlane.bytes[yRowStart + x];
      }
    }

    for (int y = 0; y < height / 2; y++) {
      final uvRowStart = uvRowStride * y;
      for (int x = 0; x < width / 2; x++) {
        final uvOffset = uvRowStart + x * uvPixelStride;
        nv21[index++] = vPlane.bytes[uvOffset];
        nv21[index++] = uPlane.bytes[uvOffset];
      }
    }

    return nv21;
  }

  InputImageRotation _rotationFromCamera(CameraDescription description) {
    // camera plugin gives sensorOrientation in degrees.
    switch (description.sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      case 0:
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  OcrFormattedData _format(String rawText) {
    // Minimal placeholder formatting. We'll enhance with real parsing later.
    // For now, just expose raw text and a few heuristics.
    final fields = <String, String>{};

    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isNotEmpty) {
      fields['merchant_or_title'] = lines.first;
    }

    // Extract dollar amounts and prefer the largest as a reasonable total.
    final amountRegex = RegExp(r'\$\s*([0-9]{1,3}(?:,[0-9]{3})*(?:\.[0-9]{2})?)');
    final amountMatches = amountRegex.allMatches(rawText).toList();
    if (amountMatches.isNotEmpty) {
      double? bestAmount;
      String? bestAmountRaw;
      for (final match in amountMatches) {
        final raw = match.group(1);
        if (raw == null) continue;
        final normalized = raw.replaceAll(',', '');
        final value = double.tryParse(normalized);
        if (value == null) continue;
        if (bestAmount == null || value > bestAmount) {
          bestAmount = value;
          bestAmountRaw = raw;
        }
      }
      if (bestAmountRaw != null) {
        fields['total_amount'] = bestAmountRaw;
      }
    }

    // Extract common date formats: MM/DD/YY(YY), MM-DD-YY(YY), YYYY-MM-DD.
    final dateRegex = RegExp(
      r'(\d{4}[-/](0?[1-9]|1[0-2])[-/](0?[1-9]|[12]\d|3[01]))'
      r'|((0?[1-9]|1[0-2])[-/](0?[1-9]|[12]\d|3[01])[-/](\d{2}|\d{4}))',
    );
    final dateMatch = dateRegex.firstMatch(rawText);
    if (dateMatch != null) {
      fields['date'] = dateMatch.group(0) ?? '';
    }

    return OcrFormattedData(rawText: rawText, scannedAt: DateTime.now(), fields: fields);
  }
}

class _PreparedImage {
  final Uint8List bytes;
  final InputImageFormat format;
  final int bytesPerRow;

  const _PreparedImage({
    required this.bytes,
    required this.format,
    required this.bytesPerRow,
  });
}
