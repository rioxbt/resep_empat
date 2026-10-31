import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;

/// varian Web: URL → NetworkImage, data-URL → MemoryImage,
/// blob:/path file → baca bytes lalu MemoryImage.
Future<ImageProvider?> resolveImageProvider(String image) async {
  if (image.isEmpty) return null;
  if (image.startsWith('http')) return NetworkImage(image);
  if (image.startsWith('data:')) {
    try {
      return MemoryImage(base64Decode(image.split(',').last));
    } catch (_) {
      return null;
    }
  }
  try {
    final bytes = await XFile(image).readAsBytes();
    if (bytes.isEmpty) return null;
    return MemoryImage(bytes);
  } catch (_) {
    return null;
  }
}