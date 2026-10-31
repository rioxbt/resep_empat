/// Penyimpanan lokal berbasis file JSON di folder aplikasi (Android/desktop).
///
/// Semua operasi aman gagal (fallback ke memori) sehingga aplikasi tetap
/// jalan di lingkungan tanpa plugin penyimpanan, mis. unit test.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();

  Directory? _dir;
  bool _available = false;
  final Map<String, Object?> _memory = {};

  bool get isPersistent => _available;

  Future<void> init() async {
    try {
      final support = await getApplicationSupportDirectory();
      _dir = Directory('${support.path}${Platform.pathSeparator}dapur_kita');
      if (!await _dir!.exists()) {
        await _dir!.create(recursive: true);
      }
      _available = true;
    } catch (_) {
      // Fallback: tanpa penyimpanan tetap (mis. saat pengujian).
      _available = false;
    }
  }

  File _file(String key) =>
      File('${_dir!.path}${Platform.pathSeparator}$key.json');

  Future<Object?> readJson(String key) async {
    if (!_available) return _memory[key];
    try {
      final f = _file(key);
      if (!await f.exists()) return null;
      return jsonDecode(await f.readAsString());
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String key, Object? value) async {
    if (!_available) {
      _memory[key] = value;
      return;
    }
    try {
      final f = _file(key);
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(value));
    } catch (_) {
      _memory[key] = value;
    }
  }

  /// Salin gambar pilihan pengguna ke folder aplikasi agar path-nya
  /// tetap valid meskipun file asli (cache galeri) terhapus.
  /// Mengembalikan path baru, atau null bila gagal.
  Future<String?> copyImageToAppDir(String sourcePath, String key) async {
    try {
      final src = File(sourcePath);
      if (!await src.exists()) return null;
      if (!_available) return sourcePath;
      final media = Directory('${_dir!.path}${Platform.pathSeparator}media');
      if (!await media.exists()) await media.create(recursive: true);
      final ext = sourcePath.contains('.')
          ? sourcePath.split('.').last.toLowerCase()
          : 'jpg';
      final dest = File('${media.path}${Platform.pathSeparator}$key.$ext');
      await src.copy(dest.path);
      return dest.path;
    } catch (_) {
      return null;
    }
  }
}