import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Inisialisasi Firebase sekali di awal aplikasi.
///
/// Bersifat **opsional**: bila konfigurasi tidak tersedia untuk platform
/// yang sedang berjalan, atau inisialisasi gagal (tanpa jaringan, tanpa
/// layanan Google Play, dsb.), aplikasi tetap berjalan penuh dalam mode
/// lokal — pengguna tidak pernah melihat layar kosong atau crash.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _attempted = false;
  static bool _available = false;

  /// true hanya bila Firebase benar-benar siap dipakai.
  static bool get isAvailable => _available;

  /// Panggil sekali dari `main()`, sebelum `runApp`.
  /// Aman dipanggil berulang: percobaan hanya dilakukan sekali.
  /// Mengembalikan true bila backend siap.
  static Future<bool> init() async {
    if (_attempted) return _available;
    _attempted = true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Cache lokal Firestore aktif agar daftar resep tetap terbaca
      // saat perangkat offline. Aman untuk web maupun Android.
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
      _available = true;
      debugPrint('[Firebase] siap — mode daring aktif.');
    } catch (error) {
      _available = false;
      debugPrint('[Firebase] tidak tersedia ($error) — memakai mode lokal.');
    }
    return _available;
  }
}
