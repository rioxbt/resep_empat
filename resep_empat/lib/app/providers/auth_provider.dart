import 'package:flutter/foundation.dart';

import '../../data/models/user_profile.dart';
import '../../data/services/auth_service.dart';

/// Status sesi pengguna.
enum AuthStatus { unknown, loggedOut, guest, loggedIn }

/// State management autentikasi: masuk, daftar, mode tamu, dan sesi.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth);

  static const String guestToken = 'guest';

  final AuthService _auth;

  AuthStatus status = AuthStatus.unknown;
  UserProfile? user;

  bool get isLoggedIn => status == AuthStatus.loggedIn && user != null;
  bool get isGuest => status == AuthStatus.guest;

  /// Id pemilik data (akun atau tamu). Dipakai repository.
  String get ownerId => isLoggedIn ? user!.id : guestToken;

  /// Pulihkan sesi tersimpan saat aplikasi dibuka.
  /// Hanya sesi akun sungguhan yang diingat (auto-login);
  /// token 'guest' dari run sebelumnya diabaikan agar aplikasi
  /// selalu mulai dari halaman login.
  Future<void> restoreSession() async {
    try {
      final token = await _auth.restoreSessionToken();
      if (token == null || token.isEmpty || token == guestToken) {
        status = AuthStatus.loggedOut;
      } else {
        user = await _auth.findUserById(token);
        status = user != null
            ? AuthStatus.loggedIn
            : AuthStatus.loggedOut;
      }
    } catch (_) {
      status = AuthStatus.loggedOut;
    }
    notifyListeners();
  }

  /// Mode tamu hanya berlaku selama sesi berjalan — tidak disimpan
  /// antar-run, sehingga aplikasi berikutnya kembali ke halaman login.
  Future<void> continueAsGuest() async {
    status = AuthStatus.guest;
    notifyListeners();
  }

  /// Masuk dengan email. Mengembalikan null saat sukses,
  /// atau pesan kesalahan siap tampil.
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      user = await _auth.signInWithEmail(email, password);
      status = AuthStatus.loggedIn;
      notifyListeners();
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat masuk. Coba lagi.';
    }
  }

  /// Daftar akun baru. Mengembalikan null saat sukses.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      user = await _auth.register(
        name: name,
        email: email,
        password: password,
      );
      status = AuthStatus.loggedIn;
      notifyListeners();
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat mendaftar. Coba lagi.';
    }
  }

  /// null = sukses; string = pesan (mis. layanan Google belum siap).
  Future<String?> signInWithGoogle() async {
    final profile = await _auth.signInWithGoogle();
    if (profile == null) {
      return 'Masuk dengan Google belum dapat digunakan karena layanan '
          'otentikasi belum dikonfigurasi. Sementara, silakan masuk dengan '
          'email.';
    }
    user = profile;
    status = AuthStatus.loggedIn;
    notifyListeners();
    return null;
  }

  /// Perbarui profil (nama, bio, foto) untuk pengguna yang login.
  Future<String?> updateProfile({String? name, String? bio, String? photoPath}) async {
    if (!isLoggedIn) return 'Anda belum masuk.';
    try {
      user = await _auth.updateProfile(
        user!.copyWith(name: name, bio: bio, photoPath: photoPath),
      );
      notifyListeners();
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menyimpan perubahan profil.';
    }
  }

  /// Setel ulang kata sandi (alur "Lupa kata sandi?").
  Future<String?> resetPassword(String email, String newPassword) async {
    try {
      await _auth.resetPassword(email, newPassword);
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal mengatur ulang kata sandi. Coba lagi.';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    user = null;
    status = AuthStatus.loggedOut;
    notifyListeners();
  }
}