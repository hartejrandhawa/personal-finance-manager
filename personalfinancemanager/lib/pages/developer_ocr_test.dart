import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../services/ocr_service.dart';

class DeveloperOcrTestPage extends StatefulWidget {
  const DeveloperOcrTestPage({super.key});

  @override
  State<DeveloperOcrTestPage> createState() => _DeveloperOcrTestPageState();
}

class _DeveloperOcrTestPageState extends State<DeveloperOcrTestPage> {
  CameraController? _controller;
  bool _initializing = true;
  String? _result;
  String? _error;
  String? _latestText;

  final OcrService _ocrService = OcrService();
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _error = 'No cameras available on this device.';
          _initializing = false;
        });
        return;
      }

      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to init camera: $e';
        _initializing = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildCroppedPreview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final previewAspectRatio = controller.value.aspectRatio;
        final containerAspectRatio =
            constraints.maxWidth / constraints.maxHeight;

        double previewWidth;
        double previewHeight;
        if (previewAspectRatio > containerAspectRatio) {
          previewHeight = constraints.maxHeight;
          previewWidth = previewHeight * previewAspectRatio;
        } else {
          previewWidth = constraints.maxWidth;
          previewHeight = previewWidth / previewAspectRatio;
        }

        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            minWidth: 0,
            minHeight: 0,
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: SizedBox(
              width: previewWidth,
              height: previewHeight,
              child: CameraPreview(controller),
            ),
          ),
        );
      },
    );
  }

  Future<void> _startScan() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (_running) return;

    debugPrint('[OCR] Developer test scan started.');

    setState(() {
      _running = true;
      _result = null;
      _error = null;
      _latestText = null;
    });

    try {
      final stream = _ocrService.scanUntilExpected(
        cameraController: controller,
        expected: const [OcrExpectedText('total')],
        onText: (text) {
          if (!mounted) return;
          setState(() {
            _latestText = text;
          });
        },
      );

      final data = await stream.first;
      if (!mounted) return;
      setState(() {
        _result = data.rawText;
        _running = false;
      });

      if (mounted) {
        Navigator.of(context).pop(_result);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'OCR scan failed: $e';
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Developer OCR Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  color: Colors.black12,
                  child: _initializing
                      ? const Center(child: CircularProgressIndicator())
                      : (_error != null)
                          ? Center(child: Text(_error!))
                          : _buildCroppedPreview(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_latestText != null && _result == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _latestText!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (_initializing || _error != null || _running)
                    ? null
                    : _startScan,
                child: Text(_running ? 'Scanning…' : 'Start OCR Scan'),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(_result!),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

