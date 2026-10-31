/// Konstanta global aplikasi.
class AppConstants {
  AppConstants._();

  static const String appName = 'ResepEmpat';
  static const String tagline =
      'Resep rumahan dari dapur orang Indonesia, ditulis oleh kita sendiri.';

  /// Integrasi Google Sign-In belum dikonfigurasi pada build ini.
  /// Setel `true` setelah kredensial/backend OAuth siap (lihat
  /// data/services/auth_service.dart).
  static const bool googleSignInConfigured = false;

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
