import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:resep_empat/app/providers/auth_provider.dart';
import 'package:resep_empat/data/models/user_profile.dart';
import 'package:resep_empat/data/services/auth_service.dart';
import 'package:resep_empat/features/auth/login_screen.dart';

/// Layanan palsu: hanya mencatat pemanggilan alur "lupa kata sandi".
class _FakeAuthService implements AuthService {
  _FakeAuthService({required this.supportsEmailReset});

  @override
  final bool supportsEmailReset;

  final List<String> resetEmails = [];
  final List<String> localResets = [];

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetEmails.add(email);
  }

  @override
  Future<void> resetPassword(String email, String newPassword) async {
    localResets.add('$email:$newPassword');
  }

  @override
  Future<String?> restoreSessionToken() async => null;

  @override
  Future<void> persistSessionToken(String token) async {}

  @override
  Future<UserProfile?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<UserProfile?> findUserById(String id) async => null;

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> signInWithEmail(String email, String password) async =>
      throw UnimplementedError();

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async =>
      throw UnimplementedError();
}

Future<void> _pumpLogin(WidgetTester tester, AuthService auth) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(auth),
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _openForgotPassword(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Lupa kata sandi?'));
  await tester.tap(find.text('Lupa kata sandi?'), warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mode daring: lupa kata sandi mengirim tautan ke email', (
    tester,
  ) async {
    final auth = _FakeAuthService(supportsEmailReset: true);
    await _pumpLogin(tester, auth);
    await _openForgotPassword(tester);

    // Dialog daring hanya meminta email — tidak ada kata sandi baru.
    // (DkFieldLabel menampilkan label dalam huruf kapital.)
    expect(find.text('Kirim tautan'), findsOneWidget);
    expect(find.text('KATA SANDI BARU'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'budi@example.com');
    await tester.tap(find.text('Kirim tautan'));
    await tester.pumpAndSettle();

    expect(auth.resetEmails, ['budi@example.com']);
    expect(auth.localResets, isEmpty);
    expect(
      find.textContaining('Tautan atur ulang sudah dikirim'),
      findsOneWidget,
    );

    // Habiskan timer snackbar agar tidak ada timer tersisa saat test selesai.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Mode lokal: lupa kata sandi mengubah sandi di perangkat', (
    tester,
  ) async {
    final auth = _FakeAuthService(supportsEmailReset: false);
    await _pumpLogin(tester, auth);

    // Email di halaman masuk ikut terisi otomatis di dialog.
    await tester.enterText(find.byType(TextField).first, 'budi@example.com');
    await _openForgotPassword(tester);

    expect(find.text('KATA SANDI BARU'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'rahasia123');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(auth.localResets, ['budi@example.com:rahasia123']);
    expect(auth.resetEmails, isEmpty);

    await tester.pump(const Duration(seconds: 4));
  });
}
