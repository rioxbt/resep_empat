import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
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
        status = user != null ? AuthStatus.loggedIn : AuthStatus.loggedOut;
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
      user = await _auth.register(name: name, email: email, password: password);
      status = AuthStatus.loggedIn;
      notifyListeners();
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat mendaftar. Coba lagi.';
    }
  }

  /// true bila alur "lupa kata sandi" memakai tautan email (mode daring).
  bool get supportsEmailReset => _auth.supportsEmailReset;

  /// null = sukses; string = pesan siap tampil (mis. Google tidak tersedia
  /// di perangkat ini, popup ditutup pengguna, atau jaringan bermasalah).
  Future<String?> signInWithGoogle() async {
    try {
      final profile = await _auth.signInWithGoogle();
      if (profile == null) {
        return AppConstants.googleSignInConfigured
            ? 'Masuk dengan Google belum tersedia di perangkat ini. '
                  'Silakan masuk dengan email dan kata sandi.'
            : 'Masuk dengan Google belum dikonfigurasi pada build ini. '
                  'Silakan masuk dengan email dan kata sandi.';
      }
      user = profile;
      status = AuthStatus.loggedIn;
      notifyListeners();
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal masuk dengan Google. Coba lagi.';
    }
  }

  /// Perbarui profil (nama, bio, foto) untuk pengguna yang login.
  Future<String?> updateProfile({
    String? name,
    String? bio,
    String? photoPath,
  }) async {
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

  /// Setel ulang kata sandi langsung di perangkat (mode lokal).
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

  /// Kirim tautan atur ulang kata sandi ke email (mode daring).
  /// null = terkirim; string = pesan kesalahan siap tampil.
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email);
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal mengirim tautan atur ulang. Coba lagi.';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    user = null;
    status = AuthStatus.loggedOut;
    notifyListeners();
  }
}
