import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

/// Small wrapper around the ML Kit plugin so the rest of the app doesn't depend
/// on plugin-specific types.
class MlkitAdapter {
  MlkitAdapter();

  /// Runs on-device OCR and returns the full plain text.
  ///
  /// Note: For live camera frames, provide raw bytes plus metadata.
  Future<String> recognizeTextFromBytes({
    required Uint8List bytes,
    required int width,
    required int height,
    required InputImageRotation rotation,
    required InputImageFormat format,
    required int bytesPerRow,
  }) async {
    final inputImage = InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: bytesPerRow,
      ),
    );

    final recognizer = GoogleMlKit.vision.textRecognizer();
    try {
      final result = await recognizer.processImage(inputImage);
      return result.text;
    } finally {
      await recognizer.close();
    }
  }
}
