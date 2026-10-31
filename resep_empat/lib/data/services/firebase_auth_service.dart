import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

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

  /// Instance plugin `google_sign_in` (Android). Disimpan agar `initialize()`
  /// hanya sekali per proses: plugin menolak pemanggilan `authenticate()`
  /// berikutnya selama sesi Google yang lama belum ditutup.
  GoogleSignIn? _google;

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

  /// Google Sign-In.
  ///
  /// - **Web**: popup Firebase (`signInWithPopup`) — perilaku F2 tetap utuh.
  /// - **Android**: plugin `google_sign_in` 7.x. ID token Google ditukar
  ///   menjadi sesi Firebase lewat `signInWithCredential`, sehingga sesi
  ///   dikelola Firebase sama seperti jalur email.
  /// - **Platform lain** (iOS/macOS/Windows/Linux) belum punya OAuth client
  ///   pada proyek ini, jadi kembalikan null supaya UI memberi pesan jujur.
  ///
  /// null berarti layanan belum tersedia — bukan keberhasilan. Pembatalan dan
  /// kegagalan dilaporkan sebagai [AuthFailure] agar pesannya spesifik.
  @override
  Future<UserProfile?> signInWithGoogle() async {
    if (kIsWeb) return _signInWithGoogleWeb();
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    return _signInWithGoogleAndroid();
  }

  /// Jalur web: dialog Google dibuka sendiri oleh Firebase.
  Future<UserProfile?> _signInWithGoogleWeb() async {
    try {
      final credential = await _auth.signInWithPopup(fb.GoogleAuthProvider());
      final user = credential.user;
      if (user == null) return null;
      return _profileFor(user);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  /// Jalur Android: `authenticate()` menampilkan pemilih akun Google, lalu ID
  /// token-nya ditukar menjadi kredensial Firebase.
  ///
  /// `serverClientId` tidak diisi manual: plugin Android membacanya dari
  /// resource `default_web_client_id` yang dihasilkan `google-services.json`
  /// (klien OAuth web tipe 3 dari proyek yang sama).
  Future<UserProfile?> _signInWithGoogleAndroid() async {
    final google = await _ensureGoogleReady();
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw AuthFailure(
          'Google tidak mengirim ID token. Periksa pendaftaran package name '
          'dan SHA-1 aplikasi ini pada proyek Firebase.',
        );
      }
      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      final signedIn = await _auth.signInWithCredential(credential);
      final user = signedIn.user;
      if (user == null) return null;
      return _profileFor(user);
    } on GoogleSignInException catch (e) {
      // Kode + keterangan plugin dicatat agar masalah konfigurasi (SHA-1,
      // klien OAuth, atau Play Services) bisa ditelusuri lewat logcat.
      debugPrint(
        '[FirebaseAuthService] Google Sign-In gagal: '
        '${e.code.name} — ${e.description}',
      );
      throw AuthFailure(_googleMessage(e));
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e));
    }
  }

  /// Siapkan plugin sekali saja. Di Android `initialize()` dipanggil tanpa
  /// argumen karena identitas klien dibaca dari file konfigurasi aplikasi.
  Future<GoogleSignIn> _ensureGoogleReady() async {
    final ready = _google;
    if (ready != null) return ready;
    final plugin = GoogleSignIn.instance;
    try {
      await plugin.initialize();
    } on GoogleSignInException catch (e) {
      throw AuthFailure(_googleMessage(e));
    }
    if (!plugin.supportsAuthenticate()) {
      throw AuthFailure(
        'Google Sign-In tidak tersedia di perangkat ini. '
        'Silakan masuk dengan email dan kata sandi.',
      );
    }
    _google = plugin;
    return plugin;
  }

  @override
  Future<void> signOut() async {
    // Sesi Google ikut ditutup: selama akun Google masih terpaut, pemanggilan
    // `authenticate()` berikutnya akan ditolak. Kegagalan di sini tidak boleh
    // menghalangi pengguna keluar dari aplikasi.
    try {
      await _google?.signOut();
    } catch (error) {
      debugPrint('[FirebaseAuthService] gagal keluar dari akun Google: $error');
    }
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

  /// Terjemahkan kegagalan plugin `google_sign_in` jadi pesan siap tampil.
  ///
  /// Kesalahan konfigurasi (mis. SHA-1 belum terdaftar atau klien OAuth
  /// Android belum dibuat) sering muncul sebagai pembatalan atau kesalahan
  /// samar, jadi pesannya menyebut kemungkinan itu secara eksplisit.
  static String _googleMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Proses masuk dengan Google dibatalkan.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Proses masuk dengan Google terputus. Coba lagi.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Konfigurasi Google Sign-In belum lengkap. Pastikan package '
            'name dan SHA-1 aplikasi sudah terdaftar di Firebase.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Layanan Google belum siap di perangkat ini. Perbarui Google '
            'Play Services lalu coba lagi.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Jendela masuk Google tidak dapat dibuka sekarang. Coba lagi.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Sesi Google berbeda dengan akun yang berjalan. Keluar dulu '
            'lalu coba lagi.';
      default:
        // `unknownError` dan kode baru dari versi plugin berikutnya; enum ini
        // boleh bertambah tanpa dianggap perubahan yang merusak.
        return 'Masuk dengan Google gagal. Bila berulang, periksa pendaftaran '
            'SHA-1 aplikasi di Firebase.';
    }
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
