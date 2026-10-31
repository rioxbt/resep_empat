import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'data/services/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final db = LocalDatabase.instance;
  await db.init();

  final prefs = await SharedPreferences.getInstance();
  runApp(ResepEmpatApp(prefs: prefs, db: db));
}
