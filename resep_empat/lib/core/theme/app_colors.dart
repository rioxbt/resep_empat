import 'package:flutter/material.dart';

/// Design tokens aplikasi ResepEmpat.
/// Warna diambil dari rancangan UI/UX: latar krem hangat, aksen kuning
/// (amber) dan merah bata (terracotta) khas dapur Indonesia.
class AppColors {
  AppColors._();

  /// Latar utama halaman (krem hangat).
  static const Color background = Color(0xFFF2EDE0);

  /// Latar kartu, kolom input, dan timer (putih tulang).
  static const Color surface = Color(0xFFFAF6EC);
  static const Color surfacePressed = Color(0xFFEFE8D8);

  /// Teks utama (hampir hitam).
  static const Color ink = Color(0xFF1F1E1B);

  /// Teks sekunder (abu hangat).
  static const Color inkSoft = Color(0xFF75705F);

  /// Garis/border tegas (hitam) dan garis pembatas lembut.
  static const Color line = Color(0xFF23221E);
  static const Color lineSoft = Color(0xFFE4DDCB);

  /// Aksen kuning/amber: pill daerah, tombol "Tulis", label perhatian.
  static const Color amber = Color(0xFFEEA61E);
  static const Color amberSoft = Color(0xFFF7DFA6);

  /// Aksen merah bata: tombol utama dan tautan.
  static const Color terracotta = Color(0xFFB23A1A);
  static const Color terracottaPressed = Color(0xFF9A3116);

  /// Warna status.
  static const Color success = Color(0xFF2E7D32);
  static const Color successSoft = Color(0xFFDCEEDC);
  static const Color error = Color(0xFFB3261E);

  /// Gradien fallback foto (saat gambar gagal dimuat).
  static const List<Color> photoFallback = [Color(0xFFF0E3C4), Color(0xFFE9D2A0)];
}
