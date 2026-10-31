import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:resep_empat/data/services/auth_service.dart';
import 'package:resep_empat/data/services/firebase_bootstrap.dart';
import 'package:resep_empat/data/services/local_database.dart';

/// Mengunci perilaku baru pada kontrak [AuthService] (F2):
/// mode lokal tidak boleh mengaku bisa mengirim email, sedangkan mode daring
/// memakai tautan email. Fallback Firebase juga harus aman secara default.
void main() {
  setUpAll(() async {
    // Tanpa plugin penyimpanan, database berjalan mode memori.
    SharedPreferences.setMockInitialValues({});
    await LocalDatabase.instance.init();
  });

  Future<LocalAuthService> localAuth() async {
    return LocalAuthService(
      LocalDatabase.instance,
      await SharedPreferences.getInstance(),
    );
  }

  group('Kontrak AuthService — mode lokal', () {
    test('tidak mengklaim dukungan tautan reset lewat email', () async {
      final auth = await localAuth();
      expect(auth.supportsEmailReset, isFalse);
    });

    test('sendPasswordResetEmail menolak dengan pesan yang jelas', () async {
      final auth = await localAuth();
      await expectLater(
        auth.sendPasswordResetEmail('budi@example.com'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            contains('mode daring'),
          ),
        ),
      );
    });

    test('daftar -> atur ulang sandi -> masuk dengan sandi baru', () async {
      final auth = await localAuth();
      final profile = await auth.register(
        name: 'Uji Dapur',
        email: 'uji.dapur@example.com',
        password: 'rahasia123',
      );
      expect(profile.id, isNotEmpty);
      expect(profile.email, 'uji.dapur@example.com');

      await auth.resetPassword('uji.dapur@example.com', 'sandiBaru456');

      // Sandi lama tidak berlaku lagi setelah diatur ulang.
      await expectLater(
        auth.signInWithEmail('uji.dapur@example.com', 'rahasia123'),
        throwsA(isA<AuthFailure>()),
      );

      final signedIn = await auth.signInWithEmail(
        'uji.dapur@example.com',
        'sandiBaru456',
      );
      expect(signedIn.id, profile.id);
    });

    test('profil dapat dibaca kembali dan diperbarui', () async {
      final auth = await localAuth();
      final profile = await auth.register(
        name: 'Profil Dapur',
        email: 'profil.dapur@example.com',
        password: 'rahasia123',
      );

      final updated = await auth.updateProfile(
        profile.copyWith(name: 'Profil Baru', bio: 'Suka masak'),
      );
      final reloaded = await auth.findUserById(profile.id);

      expect(updated.name, 'Profil Baru');
      expect(reloaded?.bio, 'Suka masak');
      expect(await auth.findUserById('tidak-ada'), isNull);
    });
  });

  group('FirebaseBootstrap', () {
    test('default aman: belum tersedia sebelum init dipanggil', () {
      expect(FirebaseBootstrap.isAvailable, isFalse);
    });
  });
}
