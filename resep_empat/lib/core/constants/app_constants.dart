/// Konstanta global aplikasi.
class AppConstants {
  AppConstants._();

  static const String appName = 'ResepEmpat';
  static const String tagline =
      'Resep rumahan dari dapur orang Indonesia, ditulis oleh kita sendiri.';

  /// Google Sign-In sudah dikonfigurasi lewat Firebase Authentication:
  /// web memakai popup, Android memakai plugin `google_sign_in` (SHA-1 debug
  /// terdaftar + Android OAuth client aktif). Dipakai AuthProvider untuk
  /// memilih pesan yang tampil saat layanan tidak tersedia di perangkat.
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
