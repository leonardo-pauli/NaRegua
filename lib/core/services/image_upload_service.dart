import 'dart:convert';
import 'dart:typed_data';

import 'package:barber_flow/core/presentation/pages/square_image_crop_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadException implements Exception {
  final String message;

  const ImageUploadException(this.message);

  @override
  String toString() => message;
}

/// Picks and compresses images into compact Base64 data URIs so photos persist
/// directly in Firestore without requiring Firebase Storage (Blaze plan).
class ImageUploadService {
  static const int maxFileSizeBytes = 250 * 1024; // ~250 KB raw (~333 KB base64)

  final ImagePicker _picker;

  ImageUploadService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static String buildStoragePath({
    required String ownerId,
    required String folder,
    String rootFolder = 'barbers',
    int? timestampMs,
  }) {
    final ts = timestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final cleanRoot = rootFolder.replaceAll(RegExp(r'^/+|/+$'), '');
    final cleanFolder = folder.replaceAll(RegExp(r'^/+|/+$'), '');
    return '$cleanRoot/$ownerId/$cleanFolder/img_$ts.jpg';
  }

  static ({double maxWidth, double maxHeight, int quality}) _compressionFor(
    String folder,
  ) {
    final clean = folder.trim().toLowerCase();
    if (clean == 'cover') {
      return (maxWidth: 720, maxHeight: 420, quality: 55);
    }
    if (clean == 'profile') {
      return (maxWidth: 320, maxHeight: 320, quality: 65);
    }
    return (maxWidth: 360, maxHeight: 360, quality: 60);
  }

  static String encodeJpegDataUri(List<int> bytes) {
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  /// Picks a high-resolution image, opens the interactive square cropper
  /// (zoom + pan), and returns a compact Base64 JPEG data URI.
  Future<String?> pickCropAndEncode(
    BuildContext context, {
    required ImageSource source,
    String title = 'Enquadrar foto',
    bool showCircleGuide = true,
    int outputSize = 360,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1400,
      maxHeight: 1400,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final rawBytes = await picked.readAsBytes();
    if (rawBytes.isEmpty) {
      throw const ImageUploadException(
        'Não foi possível ler a imagem selecionada.',
      );
    }

    if (!context.mounted) return null;

    final Uint8List? croppedBytes = await SquareImageCropPage.show(
      context,
      imageBytes: rawBytes,
      title: title,
      showCircleGuide: showCircleGuide,
      outputSize: outputSize,
    );
    if (croppedBytes == null) return null;

    if (croppedBytes.length > maxFileSizeBytes) {
      throw const ImageUploadException(
        'A imagem ficou muito grande. Tente escolher outra foto.',
      );
    }

    return encodeJpegDataUri(croppedBytes);
  }

  Future<String?> pickAndUpload({
    required ImageSource source,
    required String folder,
    String rootFolder = 'barbers',
  }) async {
    final config = _compressionFor(folder);

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: config.maxWidth,
      maxHeight: config.maxHeight,
      imageQuality: config.quality,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw const ImageUploadException(
        'Não foi possível ler a imagem selecionada.',
      );
    }
    if (bytes.length > maxFileSizeBytes) {
      throw const ImageUploadException(
        'A imagem ficou muito grande. Tente escolher outra foto.',
      );
    }

    return encodeJpegDataUri(bytes);
  }
}
