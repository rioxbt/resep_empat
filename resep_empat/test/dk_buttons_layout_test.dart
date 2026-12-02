import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resep_empat/core/theme/app_theme.dart';
import 'package:resep_empat/core/widgets/dk_buttons.dart';

/// Mengunci perbaikan bug tata letak: `DkPrimaryButton` dulu memakai
/// `Container.alignment`, sehingga di dalam bar bawah (Row + Expanded) tombol
/// memuai memenuhi batas tinggi induk — setinggi layar. Akibatnya isi halaman
/// (body Scaffold) tersisa 0 tinggi dan SnackBar bergaya floating tidak punya
/// ruang sehingga memicu assert "Floating SnackBar presented off screen".
void main() {
  testWidgets('tombol utama di bar bawah hanya setinggi isinya',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: const SizedBox.expand(key: ValueKey('isi-halaman')),
          // Susunan bar bawah yang sama dengan layar Tulis Resep dan
          // DkBottomActions.
          bottomNavigationBar: Row(
            children: [
              Expanded(
                flex: 3,
                child: DkOutlineButton(label: 'Simpan draf', onPressed: () {}),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: DkPrimaryButton(label: 'Terbitkan', onPressed: () {}),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final primary = tester.getSize(find.byType(DkPrimaryButton));
    final body = tester.getSize(find.byKey(const ValueKey('isi-halaman')));

    // Tombol sewajar mungkin dengan tombol outline di sebelahnya.
    expect(primary.height, lessThan(90));
    // Isi halaman tetap mendapat ruang (dua baris terakhir inilah yang gagal
    // sebelum perbaikan: bar menelan seluruh tinggi layar).
    expect(body.height, greaterThan(300));
  });

  testWidgets('bar bawah dengan SnackBar floating tidak melanggar layar',
      (tester) async {
    final messenger = GlobalKey<ScaffoldMessengerState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: messenger,
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: Row(
            children: [
              Expanded(
                flex: 3,
                child: DkOutlineButton(label: 'Simpan draf', onPressed: () {}),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: DkPrimaryButton(label: 'Terbitkan', onPressed: () {}),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    messenger.currentState!.showSnackBar(
      const SnackBar(
        content: Text('"Rendang Minang" berhasil diterbitkan.'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });
}
