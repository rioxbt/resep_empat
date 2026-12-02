import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'data/services/firebase_bootstrap.dart';
import 'data/services/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientasi layar hanya berlaku di perangkat; di web baris ini tidak
  // diperlukan dan hanya menambah satu langkah yang bisa gagal.
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  // Firebase bersifat opsional: bila konfigurasi tidak tersedia untuk
  // platform ini, inisialisasi gagal, atau melewati batas waktu, aplikasi
  // tetap berjalan penuh dalam mode lokal (lihat FirebaseBootstrap).
  try {
    await FirebaseBootstrap.init();
  } catch (error) {
    debugPrint('[Startup] Firebase dilewati ($error) — mode lokal dipakai.');
  }

  final db = LocalDatabase.instance;
  try {
    await db.init();
  } catch (error) {
    debugPrint('[Startup] penyimpanan lokal gagal disiapkan ($error).');
  }

  // Semua langkah di atas tidak boleh menghalangi runApp(): di web, error
  // yang lolos dari main() membuat halaman berhenti di layar putih kosong.
  final prefs = await _loadPreferences();
  runApp(ResepEmpatApp(prefs: prefs, db: db));
}

/// Ambil [SharedPreferences], atau null bila penyimpanan platform tidak
/// tersedia.
///
/// Di web, penyimpanan bisa ditolak browser (mis. localStorage diblokir).
/// Karena `main()` menunggu nilai ini sebelum `runApp`, kegagalan di sini
/// dulu berakhir sebagai halaman putih tanpa pesan apa pun. Dengan null,
/// aplikasi tetap tampil — sesi akun hanya berlaku selama aplikasi berjalan
/// (lihat [LocalAuthService]).
Future<SharedPreferences?> _loadPreferences() async {
  try {
    return await SharedPreferences.getInstance();
  } catch (error) {
    debugPrint('[Startup] SharedPreferences tidak tersedia ($error) — '
        'sesi akun hanya berlaku selama aplikasi berjalan.');
    return null;
  }
}
