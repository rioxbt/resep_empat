import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import 'local_database.dart';

/// Kegagalan autentikasi dengan pesan siap tampil ke pengguna.
class AuthFailure implements Exception {
  AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Akun tersimpan lokal: profil + salt + hash kata sandi.
/// Kata sandi TIDAK pernah disimpan sebagai teks biasa.
class AccountRecord {
  AccountRecord({
    required this.profile,
    required this.salt,
    required this.passwordHash,
  });

  final UserProfile profile;
  final String salt;
  final String passwordHash;

  factory AccountRecord.fromJson(Map<String, dynamic> json) {
    return AccountRecord(
      profile: UserProfile.fromJson(
        Map<String, dynamic>.from(json['profile'] as Map),
      ),
      salt: (json['salt'] as String?) ?? '',
      passwordHash: (json['passwordHash'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'profile': profile.toJson(),
    'salt': salt,
    'passwordHash': passwordHash,
  };
}

/// Kontrak layanan autentikasi agar UI tidak bergantung pada implementasi.
/// Nanti dapat diganti implementasi Firebase/Supabase tanpa mengubah UI.
abstract class AuthService {
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  });

  Future<UserProfile> signInWithEmail(String email, String password);

  /// null berarti layanan Google belum tersedia pada build ini.
  Future<UserProfile?> signInWithGoogle();

  Future<void> signOut();

  /// Pulihkan sesi tersimpan (id akun, atau 'guest' untuk mode tamu).
  Future<String?> restoreSessionToken();

  Future<void> persistSessionToken(String token);

  Future<UserProfile?> findUserById(String id);

  Future<UserProfile> updateProfile(UserProfile profile);

  /// Atur ulang kata sandi untuk email terdaftar (implementasi lokal).
  Future<void> resetPassword(String email, String newPassword);

  /// true bila layanan mampu mengirim tautan atur ulang ke email pemilik
  /// akun (mode daring). Mode lokal mengembalikan false sehingga UI memakai
  /// alur "isi kata sandi baru langsung".
  bool get supportsEmailReset;

  /// Kirim tautan atur ulang kata sandi ke email terdaftar.
  /// Hanya dipanggil bila [supportsEmailReset] bernilai true.
  Future<void> sendPasswordResetEmail(String email);
}

/// Implementasi lokal: akun disimpan di file JSON aplikasi dengan kata
/// sandi ber-hash (salt + SHA-256). Cocok untuk build tanpa backend;
/// pekerjaan verifikasi tetap perlu dipindahkan ke server saat tersedia.
class LocalAuthService implements AuthService {
  LocalAuthService(this._db, [this._prefs]);

  final LocalDatabase _db;

  /// Penyimpanan sesi. Boleh null bila penyimpanan platform tidak tersedia
  /// (mis. localStorage browser ditolak); sesi lalu hanya berlaku selama
  /// aplikasi berjalan supaya aplikasi tetap bisa dipakai.
  final SharedPreferences? _prefs;

  /// Sesi sementara yang dipakai saat [_prefs] tidak tersedia.
  String? _sessionFallback;

  static const String _usersKey = 'accounts';
  static const String _sessionKey = 'session_token';
  static const String guestToken = 'guest';

  final Random _secure = Random.secure();

  Future<List<AccountRecord>> _accounts() async {
    final raw = await _db.readJson(_usersKey);
    if (raw is! List) return [];
    return raw
        .map((e) => AccountRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _saveAccounts(List<AccountRecord> accounts) {
    return _db.writeJson(_usersKey, accounts.map((a) => a.toJson()).toList());
  }

  String _salt() => List.generate(
    16,
    (_) => _secure.nextInt(256),
  ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final accounts = await _accounts();
    final normalizedEmail = email.trim().toLowerCase();
    final exists = accounts.any((a) => a.profile.email == normalizedEmail);
    if (exists) {
      throw AuthFailure(
        'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
      );
    }
    final salt = _salt();
    final profile = UserProfile(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      joinedAt: DateTime.now(),
    );
    accounts.add(
      AccountRecord(
        profile: profile,
        salt: salt,
        passwordHash: _hash(password, salt),
      ),
    );
    await _saveAccounts(accounts);
    await persistSessionToken(profile.id);
    return profile;
  }

  @override
  Future<UserProfile> signInWithEmail(String email, String password) async {
    final accounts = await _accounts();
    final normalizedEmail = email.trim().toLowerCase();
    AccountRecord? match;
    for (final a in accounts) {
      if (a.profile.email == normalizedEmail) {
        match = a;
        break;
      }
    }
    if (match == null) {
      throw AuthFailure('Email belum terdaftar. Yuk daftar dulu.');
    }
    if (_hash(password, match.salt) != match.passwordHash) {
      throw AuthFailure('Kata sandi salah. Coba periksa kembali.');
    }
    await persistSessionToken(match.profile.id);
    return match.profile;
  }

  @override
  Future<UserProfile?> signInWithGoogle() async {
    // Layanan Google Sign-In belum dikonfigurasi pada build ini.
    // Mengembalikan null agar UI menampilkan pesan jujur,
    // bukan seolah-olah proses masuk berhasil.
    return null;
  }

  @override
  Future<void> signOut() async {
    final prefs = _prefs;
    if (prefs == null) {
      _sessionFallback = null;
      return;
    }
    await prefs.remove(_sessionKey);
  }

  @override
  Future<String?> restoreSessionToken() async =>
      _prefs?.getString(_sessionKey) ?? _sessionFallback;

  @override
  Future<void> persistSessionToken(String token) async {
    final prefs = _prefs;
    if (prefs == null) {
      // Tanpa penyimpanan platform, sesi diingat sampai aplikasi ditutup.
      _sessionFallback = token;
      return;
    }
    await prefs.setString(_sessionKey, token);
  }

  @override
  Future<UserProfile?> findUserById(String id) async {
    if (id == guestToken) return null;
    final accounts = await _accounts();
    for (final a in accounts) {
      if (a.profile.id == id) return a.profile;
    }
    return null;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final accounts = await _accounts();
    final index = accounts.indexWhere((a) => a.profile.id == profile.id);
    if (index == -1) {
      throw AuthFailure('Akun tidak ditemukan. Silakan masuk kembali.');
    }
    accounts[index] = AccountRecord(
      profile: profile,
      salt: accounts[index].salt,
      passwordHash: accounts[index].passwordHash,
    );
    await _saveAccounts(accounts);
    return profile;
  }

  @override
  Future<void> resetPassword(String email, String newPassword) async {
    final accounts = await _accounts();
    final normalizedEmail = email.trim().toLowerCase();
    final index = accounts.indexWhere(
      (a) => a.profile.email == normalizedEmail,
    );
    if (index == -1) {
      throw AuthFailure('Email belum terdaftar. Yuk daftar dulu.');
    }
    final newSalt = _salt();
    accounts[index] = AccountRecord(
      profile: accounts[index].profile,
      salt: newSalt,
      passwordHash: _hash(newPassword, newSalt),
    );
    await _saveAccounts(accounts);
  }

  /// Mode lokal tidak dapat mengirim email: reset dilakukan langsung
  /// di perangkat dengan kata sandi baru.
  @override
  bool get supportsEmailReset => false;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    throw AuthFailure(
      'Kirim tautan reset ke email hanya tersedia pada mode daring. '
      'Sementara, isi kata sandi baru secara langsung.',
    );
  }

  /// Pesan untuk tombol Google pada UI.
  static String get googleUnavailableMessage =>
      'Masuk dengan Google belum dapat digunakan karena layanan otentikasi '
      'belum dikonfigurasi. Sementara, silakan masuk dengan email.';
}
