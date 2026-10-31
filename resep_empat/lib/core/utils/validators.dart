/// Validasi input formulir (bahasa Indonesia).
/// Validasi di sini mempertegas UX; validasi akhir tetap dilakukan
/// pada sumber data/backend saat nanti diintegrasikan.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email belum diisi.';
    if (!_emailRegex.hasMatch(v)) return 'Format email belum benar.';
    return null;
  }

  static String? password(String? value, {int minLength = 8}) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi belum diisi.';
    if (v.length < minLength) return 'Kata sandi minimal $minLength karakter.';
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama belum diisi.';
    if (v.length < 2) return 'Nama minimal 2 karakter.';
    return null;
  }

  static String? required(String? value, String fieldName) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$fieldName belum diisi.';
    return null;
  }

  /// Angka wajib > 0 (porsi, menit, jumlah bahan).
  static String? positiveNumber(String? value, String fieldName) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$fieldName belum diisi.';
    final n = int.tryParse(v) ?? double.tryParse(v);
    if (n == null) return '$fieldName harus berupa angka.';
    if (n <= 0) return '$fieldName harus lebih dari 0.';
    return null;
  }
}
