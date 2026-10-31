import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'data/services/firebase_bootstrap.dart';
import 'data/services/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Firebase bersifat opsional: bila konfigurasi tidak tersedia untuk
  // platform ini atau inisialisasi gagal, aplikasi tetap berjalan penuh
  // dalam mode lokal (lihat FirebaseBootstrap).
  await FirebaseBootstrap.init();

  final db = LocalDatabase.instance;
  await db.init();

  final prefs = await SharedPreferences.getInstance();
  runApp(ResepEmpatApp(prefs: prefs, db: db));
}
