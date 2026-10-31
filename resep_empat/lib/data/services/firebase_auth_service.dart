import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';

/// Implementasi [AuthService] di atas Firebase Authentication + Firestore.
///
/// - Kredensial (email, kata sandi, token Google) dikelola penuh oleh
///   Firebase; kata sandi tidak pernah menyentuh kode aplikasi.
/// - Profil pengguna disimpan pada dokumen `users/{uid}` agar dapat dibaca
///   dari perangkat lain. `firestore.rules` membatasi akses hanya ke uid
///   pemiliknya sendiri.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({fb.FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? fb.FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const String _usersCollection = 'users';

  /// Id akun tamu pada mode lokal — tidak pernah ada di Firestore.
  static const String _guestToken = 'guest';

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(_usersCollection);

  /// Firebase mengirim tautan atur ulang lewat email.
  @override
  bool get supportsEmailReset => true;

  // --- Daftar & masuk -------------------------------------------------------

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthFailure('Pendaftaran gagal: akun tidak terbentuk.');
      }
      await user.updateDisplayName(cleanName);
      final profile = UserProfile(
        id: user.uid,
        name: cleanName,
        email: cleanEmail,
        joinedAt: DateTime.now(),
      );
      await _createProfileDocument(profile);
      return profile;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  @override
  Future<UserProfile> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AuthFailure('Masuk gagal: sesi tidak terbentuk.');
      }
      return _profileFor(user);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  /// Google Sign-In lewat popup Firebase (khusus web pada build ini).
  ///
  /// Android/iOS memerlukan plugin `google_sign_in` beserta SHA-1
  /// fingerprint yang terdaftar. Selama itu belum ada, kembalikan null
  /// supaya UI menampilkan pesan jujur — bukan seolah-olah berhasil.
  @override
  Future<UserProfile?> signInWithGoogle() async {
    if (!kIsWeb) return null;
    try {
      final credential = await _auth.signInWithPopup(fb.GoogleAuthProvider());
      final user = credential.user;
      if (user == null) return null;
      return _profileFor(user);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- Sesi -----------------------------------------------------------------

  /// Firebase menyimpan sesinya sendiri (web: IndexedDB, Android: Keystore),
  /// jadi token cukup dibaca dari `currentUser`.
  @override
  Future<String?> restoreSessionToken() async {
    try {
      final current = _auth.currentUser;
      if (current != null) return current.uid;
      // Emisi pertama menunggu Firebase selesai memulihkan sesi tersimpan,
      // agar aplikasi tidak salah menampilkan halaman masuk.
      final restored = await _auth.authStateChanges().first.timeout(
        const Duration(seconds: 8),
        onTimeout: () => _auth.currentUser,
      );
      return restored?.uid;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> persistSessionToken(String token) async {
    // Tidak ada yang perlu disimpan: Firebase menangani persistensi sesi.
  }

  // --- Profil ---------------------------------------------------------------

  @override
  Future<UserProfile?> findUserById(String id) async {
    if (id.isEmpty || id == _guestToken) return null;
    final current = _auth.currentUser;
    try {
      final data = (await _users.doc(id).get()).data();
      if (data != null) {
        if (current != null && current.uid == id) {
          return _mergeProfile(current, data);
        }
        return _profileFromDocument(id, data);
      }
    } catch (_) {
      // Offline atau akses ditolak: sesi tetap boleh berjalan selama uid
      // yang diminta cocok dengan token autentikasi.
    }
    if (current != null && current.uid == id) {
      return _profileFromAuthUser(current);
    }
    return null;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final current = _auth.currentUser;
    if (current == null || current.uid != profile.id) {
      throw AuthFailure('Sesi berakhir. Silakan masuk kembali.');
    }
    try {
      await _saveProfile(profile);
      if (current.displayName != profile.name) {
        await current.updateDisplayName(profile.name);
      }
      return profile;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    } on FirebaseException catch (e) {
      throw AuthFailure(_firestoreMessage(e));
    }
  }

  // --- Kata sandi -----------------------------------------------------------

  /// Pada mode daring, kata sandi tidak bisa diganti langsung dari klien.
  /// Alur yang benar adalah mengirim tautan atur ulang ke email pemilik akun.
  @override
  Future<void> resetPassword(String email, String newPassword) async {
    await sendPasswordResetEmail(email);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  // --- Pembantu internal ----------------------------------------------------

  /// Ambil profil dari Firestore; bila dokumen belum ada (mis. akun baru
  /// lewat Google), buat sekarang. Bila Firestore bermasalah, tetap
  /// kembalikan profil dasar dari data autentikasi agar pengguna bisa masuk.
  Future<UserProfile> _profileFor(fb.User user) async {
    try {
      final data = (await _users.doc(user.uid).get()).data();
      if (data != null) return _mergeProfile(user, data);
      final created = _profileFromAuthUser(user);
      await _saveProfile(created);
      return created;
    } catch (_) {
      return _profileFromAuthUser(user);
    }
  }

  /// Simpan profil awal tanpa menggagalkan pendaftaran: akun Firebase sudah
  /// terbentuk, sehingga kegagalan simpan (mis. aturan Firestore masih
  /// terkunci) tidak boleh membuat pengguna melihat pesan "gagal daftar".
  /// Profil akan dibuat ulang saat dokumennya pertama kali dibaca.
  Future<void> _createProfileDocument(UserProfile profile) async {
    try {
      await _saveProfile(profile);
    } catch (error) {
      debugPrint('[FirebaseAuthService] profil awal belum tersimpan: $error');
    }
  }

  Future<void> _saveProfile(UserProfile profile) async {
    await _users.doc(profile.id).set(<String, dynamic>{
      'name': profile.name,
      'email': profile.email,
      'bio': profile.bio,
      // F2 masih menyimpan path/URL apa adanya; unggahan berkas ke Cloud
      // Storage direncanakan pada tahap berikutnya (F4).
      'photoUrl': profile.photoPath,
      'joinedAt': profile.joinedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(profile.joinedAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static UserProfile _profileFromAuthUser(fb.User user) {
    final displayName = user.displayName?.trim() ?? '';
    return UserProfile(
      id: user.uid,
      name: displayName.isEmpty ? _fallbackName(user) : displayName,
      email: user.email ?? '',
      photoPath: user.photoURL ?? '',
      joinedAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  static UserProfile _mergeProfile(fb.User user, Map<String, dynamic> data) {
    final base = _profileFromAuthUser(user);
    final name = (data['name'] as String?)?.trim() ?? '';
    final email = (data['email'] as String?)?.trim() ?? '';
    final photo = (data['photoUrl'] as String?)?.trim() ?? '';
    return UserProfile(
      id: user.uid,
      name: name.isEmpty ? base.name : name,
      email: email.isEmpty ? base.email : email,
      bio: (data['bio'] as String?) ?? '',
      photoPath: photo.isEmpty ? base.photoPath : photo,
      joinedAt: _toDate(data['joinedAt']) ?? base.joinedAt,
    );
  }

  static UserProfile _profileFromDocument(
    String id,
    Map<String, dynamic> data,
  ) {
    final name = (data['name'] as String?)?.trim() ?? '';
    return UserProfile(
      id: id,
      name: name.isEmpty ? 'Pengguna ResepEmpat' : name,
      email: (data['email'] as String?)?.trim() ?? '',
      bio: (data['bio'] as String?) ?? '',
      photoPath: (data['photoUrl'] as String?)?.trim() ?? '',
      joinedAt: _toDate(data['joinedAt']),
    );
  }

  static DateTime? _toDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static String _fallbackName(fb.User user) {
    final email = user.email ?? '';
    final local = email.contains('@') ? email.split('@').first : email;
    return local.trim().isEmpty ? 'Pengguna ResepEmpat' : local.trim();
  }

  /// Terjemahkan kesalahan Firestore (dokumen profil) jadi pesan siap tampil.
  static String _firestoreMessage(FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Server menolak perubahan profil. Aturan Firestore belum '
          'membuka akses tulis untuk dokumen pengguna.';
    }
    if (error.code == 'unavailable') {
      return 'Koneksi ke server terputus. Periksa jaringan Anda.';
    }
    return 'Gagal menyimpan profil: ${error.message ?? error.code}';
  }

  /// Terjemahkan kode kesalahan Firebase menjadi pesan siap tampil.
  static String _messageFor(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan. Hubungi pengelola aplikasi.';
      case 'user-not-found':
        return 'Email belum terdaftar. Yuk daftar dulu.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah. Coba periksa kembali.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter.';
      case 'operation-not-allowed':
        return 'Metode masuk ini belum diaktifkan. Hubungi pengelola aplikasi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan coba lagi beberapa saat.';
      case 'requires-recent-login':
        return 'Silakan masuk ulang sebelum mengubah data ini.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
      case 'popup-blocked':
        return 'Proses masuk dengan Google dibatalkan.';
      case 'account-exists-with-different-credential':
        return 'Email ini sudah terdaftar dengan metode masuk lain. '
            'Silakan masuk memakai email dan kata sandi.';
      default:
        return error.message ?? 'Terjadi kesalahan autentikasi. Coba lagi.';
    }
  }
}
