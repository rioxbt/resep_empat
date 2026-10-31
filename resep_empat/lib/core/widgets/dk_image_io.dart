import 'dart:io';

import 'package:flutter/material.dart';

/// varian IO (Android/desktop): URL → NetworkImage, path lokal → FileImage.
Future<ImageProvider?> resolveImageProvider(String image) async {
  if (image.isEmpty) return null;
  if (image.startsWith('http')) return NetworkImage(image);
  final file = File(image);
  if (file.existsSync()) return FileImage(file);
  return null;
}