import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:resep_empat/app/providers/auth_provider.dart';
import 'package:resep_empat/data/models/user_profile.dart';
import 'package:resep_empat/data/services/auth_service.dart';
import 'package:resep_empat/features/auth/login_screen.dart';

/// Layanan palsu untuk alur Google Sign-In (F2b): perilaku Google diatur per
/// test sehingga cabang "dibatalkan", "belum tersedia", dan "gagal" dapat
/// diuji tanpa perangkat Android maupun Firebase yang tersambung.
class _FakeGoogleAuthService implements AuthService {
  _FakeGoogleAuthService(this._onGoogle);

  /// Google menolak dengan pesan yang harus tampil apa adanya, misalnya
  /// dibatalkan pengguna atau konfigurasi OAuth belum lengkap.
  _FakeGoogleAuthService.failing(AuthFailure failure)
    : _onGoogle = (() async {
        throw failure;
      });

  /// Kegagalan di luar kontrak [AuthFailure].
  _FakeGoogleAuthService.crashing()
    : _onGoogle = (() async {
        throw StateError('koneksi putus di tengah jalan');
      });

  /// Layanan belum tersedia di perangkat ini (mis. platform tanpa OAuth).
  _FakeGoogleAuthService.unavailable() : _onGoogle = (() async => null);

  final Future<UserProfile?> Function() _onGoogle;

  int googleCalls = 0;

  @override
  Future<UserProfile?> signInWithGoogle() {
    googleCalls++;
    return _onGoogle();
  }

  @override
  bool get supportsEmailReset => true;

  @override
  Future<String?> restoreSessionToken() async => null;

  @override
  Future<void> persistSessionToken(String token) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<UserProfile?> findUserById(String id) async => null;

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> resetPassword(String email, String newPassword) async {}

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

/// Tekan tombol "Masuk dengan Google" di halaman masuk dan kembalikan
/// provider yang dipakai layar tersebut.
Future<AuthProvider> _tapGoogle(WidgetTester tester, AuthService auth) async {
  final provider = AuthProvider(auth);
  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>.value(
      value: provider,
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
  await tester.pump();

  final button = find.text('Masuk dengan Google');
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button, warnIfMissed: false);
  await tester.pumpAndSettle();
  return provider;
}

void main() {
  testWidgets('Dibatalkan pengguna: pesan jujur, sesi tidak terbentuk', (
    tester,
  ) async {
    final auth = _FakeGoogleAuthService.failing(
      AuthFailure('Proses masuk dengan Google dibatalkan.'),
    );
    final provider = await _tapGoogle(tester, auth);

    // Tombol benar-benar tertekan: kalau tidak, test ini gagal dengan jelas.
    expect(auth.googleCalls, 1);
    expect(
      find.text('Proses masuk dengan Google dibatalkan.'),
      findsOneWidget,
    );
    expect(provider.isLoggedIn, isFalse);
    expect(provider.user, isNull);
    expect(tester.takeException(), isNull);

    // Habiskan timer snackbar agar tidak ada timer tersisa saat test selesai.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Konfigurasi belum lengkap: pesan menyebut SHA-1, tanpa crash', (
    tester,
  ) async {
    final auth = _FakeGoogleAuthService.failing(
      AuthFailure(
        'Konfigurasi Google Sign-In belum lengkap. Pastikan package '
        'name dan SHA-1 aplikasi sudah terdaftar di Firebase.',
      ),
    );
    final provider = await _tapGoogle(tester, auth);

    expect(auth.googleCalls, 1);
    expect(find.textContaining('SHA-1'), findsOneWidget);
    expect(provider.isLoggedIn, isFalse);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Belum tersedia di perangkat: tidak dianggap berhasil', (
    tester,
  ) async {
    final auth = _FakeGoogleAuthService.unavailable();
    final provider = await _tapGoogle(tester, auth);

    expect(auth.googleCalls, 1);
    expect(find.textContaining('belum tersedia di perangkat ini'), findsOneWidget);
    expect(provider.isLoggedIn, isFalse);
    expect(provider.user, isNull);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Kegagalan tak terduga: pesan umum, tidak ada error lepas', (
    tester,
  ) async {
    final auth = _FakeGoogleAuthService.crashing();
    final provider = await _tapGoogle(tester, auth);

    expect(auth.googleCalls, 1);
    expect(find.text('Gagal masuk dengan Google. Coba lagi.'), findsOneWidget);
    expect(provider.isLoggedIn, isFalse);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Berhasil: sesi terbentuk dan tanpa pesan kesalahan', (
    tester,
  ) async {
    const profile = UserProfile(
      id: 'uid-google',
      name: 'Sari Dapur',
      email: 'sari@example.com',
    );
    final auth = _FakeGoogleAuthService(() async => profile);
    final provider = await _tapGoogle(tester, auth);

    expect(auth.googleCalls, 1);
    expect(provider.isLoggedIn, isTrue);
    expect(provider.user?.id, 'uid-google');
    expect(provider.user?.email, 'sari@example.com');
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
