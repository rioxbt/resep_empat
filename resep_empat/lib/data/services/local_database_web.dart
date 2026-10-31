import 'dart:convert';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal varian Web: JSON dipersist ke SharedPreferences
/// (di browser: localStorage). Gambar pilihan pengguna disimpan sebagai
/// data-URL base64 agar tetap tampil setelah halaman dimuat ulang.
///
/// Semua operasi aman gagal (fallback ke memori) sehingga aplikasi tetap
/// jalan bila penyimpanan browser tidak tersedia.
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();

  SharedPreferences? _prefs;
  bool _available = false;
  final Map<String, Object?> _memory = {};

  bool get isPersistent => _available;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _available = true;
    } catch (_) {
      // Fallback: tanpa penyimpanan tetap (mis. mode privasi browser).
      _available = false;
    }
  }

  Future<Object?> readJson(String key) async {
    if (!_available) return _memory[key];
    try {
      final raw = _prefs!.getString(key);
      if (raw == null) return null;
      return jsonDecode(raw);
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
      await _prefs!.setString(key, jsonEncode(value));
    } catch (_) {
      _memory[key] = value;
    }
  }

  /// Di web, path dari image_picker berupa blob-URL sementara. Agar foto
  /// tetap tampil setelah halaman dimuat ulang, isi berkas diubah menjadi
  /// data-URL base64. Mengembalikan data-URL, atau null bila gagal.
  Future<String?> copyImageToAppDir(String sourcePath, String key) async {
    if (!sourcePath.startsWith('blob:') &&
        !sourcePath.startsWith('data:') &&
        !sourcePath.startsWith('http')) {
      return sourcePath;
    }
    if (sourcePath.startsWith('data:')) return sourcePath;
    try {
      final bytes = await XFile(sourcePath).readAsBytes();
      if (bytes.isEmpty) return null;
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (_) {
      return null;
    }
  }
}