import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../utils/ocr_import_session.dart';
import '../models/transaction.dart';
import 'validate_upload.dart';

class AddNewReceiptPage extends StatefulWidget {
  const AddNewReceiptPage({super.key});

  @override
  State<AddNewReceiptPage> createState() => _AddNewReceiptPageState();
}

class _AddNewReceiptPageState extends State<AddNewReceiptPage> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  String? _capturedImagePath;
  final ImagePicker _imagePicker = ImagePicker();
  String? _latestOcrText;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.yuv420,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        setState(() {
          _capturedImagePath = image.path;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image selected! Processing...')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error selecting image: $e')),
        );
      }
    }
  }

  Future<void> _startOcrImportFlow() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    debugPrint('[OCR] Start scan button tapped.');

    final vm = OcrImportSession.viewModel;

    // For now, we don't have account selection here yet.
    // Use a placeholder account id until accounts are wired.
    const accountId = 1;

    vm.configureExpectedFromTransaction(
      TransactionModel(
        accountId: accountId,
        transactionDate: DateTime.now(),
        transactionName: 'Receipt',
        amount: 0,
        transactionType: TransactionType.debit,
        sourceType: TransactionSourceType.receipt,
      ),
    );

    setState(() {
      _latestOcrText = null;
    });

    final result = await vm.startScan(
      _cameraController!,
      onText: (text) {
        if (!mounted) return;
        setState(() {
          _latestOcrText = text;
        });
      },
    );

    if (result != null) {
      vm.loadFromOcrResult(accountId: accountId, data: result);

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const ValidateUploadPage(
            source: ValidateUploadSource.receipt,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  // Remove custom cropping to show the raw camera preview.
  Widget _buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return CameraPreview(_cameraController!);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _capturedImagePath != null
                ? Image.file(
                    File(_capturedImagePath!),
                    fit: BoxFit.cover,
                  )
                : (_isCameraInitialized && _cameraController != null)
                    ? _buildCameraPreview()
                    : Container(
                        color: Colors.black,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Initializing camera...',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
          ),

          // Semi-transparent app bar overlay
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              color: Colors.black.withValues(alpha: 0.5),
              padding: EdgeInsets.only(
                top: topPadding,
                left: 8,
                right: 8,
                bottom: 8,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add New Receipt',
                      style: textTheme.headlineLarge?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Semi-transparent scan instructions overlay
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Scan Instructions:',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildInstructionItem(
                    context,
                    '1.',
                    'Position the camera to the receipt',
                    textColor: Colors.white,
                  ),
                  _buildInstructionItem(
                    context,
                    '2.',
                    'Ensure the entire receipt, or at least the region displaying the payment information, can be captured by scanner below.',
                    textColor: Colors.white,
                  ),
                  _buildInstructionItem(
                    context,
                    '3.',
                    'Hold steady for few seconds, then the app would recognize the payment information.',
                    textColor: Colors.white,
                  ),
                  if (_latestOcrText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _latestOcrText!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickImageFromGallery,
                          icon: const Icon(Icons.photo_library, color: Colors.white),
                          label: Text(
                            'Select image from device',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: Colors.white),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              _isCameraInitialized && _cameraController != null
                                  ? _startOcrImportFlow
                                  : null,
                          icon: const Icon(Icons.document_scanner),
                          label: const Text('Scan & import'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(
    BuildContext context,
    String number,
    String text, {
    Color? textColor,
  }) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: textColor,
        );
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number, style: style),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: style),
          ),
        ],
      ),
    );
  }
}

