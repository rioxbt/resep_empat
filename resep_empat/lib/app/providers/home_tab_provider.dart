import 'package:flutter/foundation.dart';

/// Sumber kebenaran tunggal untuk tab aktif pada [MainShell].
/// Disimpan di provider agar bisa di-reset dari luar shell
/// (mis. klik "Lihat resep tanpa masuk" di halaman login harus
/// mendarat di tab Beranda, bukan tab terakhir yang dipilih).
class HomeTabProvider extends ChangeNotifier {
  int _index = 0;

  /// Indeks tab aktif (0 Beranda, 1 Jelajah, 2 Tersimpan, 3 Profil).
  int get index => _index;

  /// Pindah ke tab [i]. Tidak memberi tahu listeners bila nilainya sama,
  /// sehingga aman dipanggil berulang.
  void go(int i) {
    if (_index == i) return;
    _index = i;
    notifyListeners();
  }
}
