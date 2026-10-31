/// Konstanta global aplikasi.
class AppConstants {
  AppConstants._();

  static const String appName = 'ResepEmpat';
  static const String tagline =
      'Resep rumahan dari dapur orang Indonesia, ditulis oleh kita sendiri.';

  /// Google Sign-In sudah dikonfigurasi lewat Firebase Authentication
  /// (web: popup). Android menyusul setelah SHA-1 didaftarkan — lihat
  /// data/services/firebase_auth_service.dart. Dipakai AuthProvider untuk
  /// memilih pesan yang tampil saat layanan tidak tersedia.
  static const bool googleSignInConfigured = true;

  /// Daftar satuan bahan yang tersedia di form tulis resep.
  static const List<String> ingredientUnits = [
    '',
    'g',
    'kg',
    'ml',
    'l',
    'sdm',
    'sdt',
    'butir',
    'siung',
    'batang',
    'cm',
    'lembar',
    'ekor',
    'buah',
    'ikat',
    'kotak',
  ];

  /// Satuan tak terukur (tidak diskalakan mengikuti porsi).
  static const List<String> unscaledKeywords = ['secukupnya', 'sesuai selera'];
}
