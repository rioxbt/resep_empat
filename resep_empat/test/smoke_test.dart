import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:resep_empat/app/app.dart';
import 'package:resep_empat/data/services/local_database.dart';

void main() {
  setUpAll(() async {
    // Persiapan plugin di luar zona FakeAsync agar pemanggilan channel
    // tidak menggantung. Setelah init, database berjalan mode memori.
    SharedPreferences.setMockInitialValues({});
    await LocalDatabase.instance.init();
  });

  testWidgets('Tamu: masuk tanpa akun -> beranda menampilkan resep awal',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final db = LocalDatabase.instance;

    await tester.pumpWidget(ResepEmpatApp(prefs: prefs, db: db));

    // Splash -> halaman masuk.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Lihat resep tanpa masuk'), findsOneWidget);

    // Masuk sebagai tamu (teks di bawah layar -> pastikan terlihat).
    await tester.ensureVisible(find.text('Lihat resep tanpa masuk'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Lihat resep tanpa masuk'),
        warnIfMissed: false);
    await tester.pump(); // mulai pergantian state.
    await tester.pump(const Duration(milliseconds: 700)); // lewati skeleton.
    await tester.pump(const Duration(milliseconds: 300));

    // Beranda memuat resep data awal.
    expect(find.text('Rendang Minang'), findsOneWidget);

    // Gulir ke bawah untuk resep berikutnya.
    await tester.scrollUntilVisible(
      find.text('Soto Ayam Lamongan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Soto Ayam Lamongan'), findsOneWidget);
  });
}