import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/dk_logo.dart';
import '../data/repositories/recipe_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/firebase_auth_service.dart';
import '../data/services/firebase_bootstrap.dart';
import '../data/services/local_database.dart';
import '../features/auth/login_screen.dart';
import '../features/main_shell.dart';
import 'providers/auth_provider.dart';
import 'providers/home_tab_provider.dart';
import 'routes.dart';

/// Widget akar aplikasi: mendaftarkan dependency & state global.
class ResepEmpatApp extends StatelessWidget {
  const ResepEmpatApp({
    super.key,
    this.prefs,
    required this.db,
    this.authService,
  });

  /// Penyimpanan sesi akun lokal. Boleh null bila penyimpanan platform tidak
  /// tersedia (mis. localStorage browser ditolak): mode daring (Firebase)
  /// tidak memakainya, sedangkan mode lokal memakai sesi sementara
  /// (lihat LocalAuthService).
  final SharedPreferences? prefs;
  final LocalDatabase db;

  /// Layanan autentikasi pilihan. Bila null, aplikasi memilih otomatis:
  /// FirebaseAuthService saat Firebase siap (lihat FirebaseBootstrap),
  /// atau LocalAuthService untuk mode luring penuh — termasuk pada
  /// pengujian widget yang tidak boleh bergantung pada jaringan.
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalDatabase>.value(value: db),
        Provider<AuthService>(
          create: (_) =>
              authService ??
              (FirebaseBootstrap.isAvailable
                  ? FirebaseAuthService()
                  : LocalAuthService(db, prefs)),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(context.read<AuthService>()),
        ),
        ChangeNotifierProvider<HomeTabProvider>(
          create: (_) => HomeTabProvider(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RecipeRepository>(
          create: (c) => RecipeRepository(db),
          update: (context, auth, repo) {
            final repository = repo!;
            final owner = auth.ownerId;
            if (repository.ownerId != owner || !repository.isLoaded) {
              // Muat data milik pemilik (akun/tamu) di luar build.
              unawaited(repository.setOwner(owner));
            }
            return repository;
          },
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const AuthGate(),
      ),
    );
  }
}

/// Gerbang sesi: splash -> login -> shell utama (guru navigasi).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // Pulihkan sesi tersimpan sekali di awal.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;
    switch (status) {
      case AuthStatus.unknown:
        return const _SplashView();
      case AuthStatus.loggedOut:
        return const LoginScreen();
      case AuthStatus.guest:
      case AuthStatus.loggedIn:
        return const MainShell();
    }
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DkLogo(fontSize: 40),
            const SizedBox(height: 28),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.terracotta),
            ),
          ],
        ),
      ),
    );
  }
}
