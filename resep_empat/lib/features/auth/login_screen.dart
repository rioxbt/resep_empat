import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../app/providers/home_tab_provider.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_logo.dart';
import '../../core/widgets/dk_text_field.dart';

/// Halaman masuk — mengikuti desain halaman pertama PDF:
/// logo besar, tagline, email, kata sandi, lupa sandi, Masuk,
/// Masuk dengan Google, daftar, dan masuk tanpa akun.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;
  AuthProvider? _auth;
  AuthStatus? _lastHandledStatus;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    _auth!.addListener(_onAuthChanged);
    _lastHandledStatus = _auth!.status;
  }

  @override
  void dispose() {
    _auth?.removeListener(_onAuthChanged);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Saat status auth berubah (tamu/login sukses), tutup semua route
  /// auth yang menumpuk di atas shell utama. Bila login adalah halaman
  /// root, AuthGate yang menukar home — popUntil tidak melakukan apa pun.
  void _onAuthChanged() {
    final provider = _auth;
    if (provider == null) return;
    final status = provider.status;
    if (status == _lastHandledStatus) return;
    _lastHandledStatus = status;
    if (status == AuthStatus.guest || status == AuthStatus.loggedIn) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final error = await context.read<AuthProvider>().signInWithEmail(
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      // Sukses masuk (termasuk login-ulang akun sama yang tak mengubah
      // status): tutup semua route auth yang menumpuk di atas shell.
      _closeAuthRoutes();
    }
  }

  /// Tutup semua route auth di atas shell utama. Aman dipanggil saat
  /// login adalah halaman root (canPop == false → tidak melakukan apa pun).
  void _closeAuthRoutes() {
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
  }

  Future<void> _google() async {
    final error = await context.read<AuthProvider>().signInWithGoogle();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      // Sukses masuk: tutup route auth yang menumpuk (bila ada).
      _closeAuthRoutes();
    }
  }

  Future<void> _forgotPassword() async {
    final auth = context.read<AuthProvider>();

    // Mode daring: kata sandi dikelola Firebase sehingga hanya bisa diganti
    // lewat tautan yang dikirim ke email pemilik akun.
    if (auth.supportsEmailReset) {
      final email = await showDialog<String>(
        context: context,
        builder: (_) => _EmailResetDialog(initialEmail: _email.text),
      );
      if (!mounted || email == null) return;
      if (Validators.email(email) != null) {
        _showMessage('Periksa kembali alamat email Anda.');
        return;
      }
      final error = await auth.sendPasswordResetEmail(email);
      if (!mounted) return;
      _showMessage(
        error ??
            'Tautan atur ulang sudah dikirim ke $email. '
                'Periksa kotak masuk dan folder spam.',
      );
      return;
    }

    // Mode lokal: kata sandi baru disimpan langsung di perangkat ini.
    final credentials = await showDialog<_ResetCredentials>(
      context: context,
      builder: (_) => _LocalResetDialog(initialEmail: _email.text),
    );
    if (!mounted || credentials == null) return;
    if (Validators.password(credentials.password) != null ||
        Validators.email(credentials.email) != null) {
      _showMessage('Periksa kembali email dan kata sandi baru.');
      return;
    }
    final error = await auth.resetPassword(
      credentials.email,
      credentials.password,
    );
    if (!mounted) return;
    _showMessage(
      error ??
          'Kata sandi berhasil diperbarui. Silakan masuk dengan sandi baru.',
    );
  }

  /// Snackbar singkat untuk pesan hasil aksi.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continueAsGuest() async {
    await context.read<AuthProvider>().continueAsGuest();
    // Selalu mendarat di Beranda, bukan tab terakhir (mis. Profil,
    // tempat tombol "Masuk" diklik). Harus sebelum popUntil karena
    // pop menutup halaman ini dan me-dispose State-nya.
    if (!mounted) return;
    context.read<HomeTabProvider>().go(0);
    // Kasus tamu-berulang: status tidak berubah (tetap guest) sehingga
    // listener berbasis perubahan status tidak terpicu — tutup route
    // auth yang menumpuk langsung dari sini.
    _closeAuthRoutes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DkLogo(fontSize: 56, stacked: true),
                const SizedBox(height: 18),
                const Text(
                  AppConstants.tagline,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.4,
                    color: AppColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 36),
                DkTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
                const SizedBox(height: 22),
                DkTextField(
                  controller: _password,
                  label: 'Kata sandi',
                  hint: 'Minimal 8 karakter',
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: Validators.password,
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: _forgotPassword,
                  child: const Text(
                    'Lupa kata sandi?',
                    style: TextStyle(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                DkPrimaryButton(
                  label: 'Masuk',
                  onPressed: _submit,
                  loading: _loading,
                ),
                const SizedBox(height: 14),
                DkOutlineButton(
                  label: 'Masuk dengan Google',
                  onPressed: _google,
                  expanded: true,
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Flexible: teks boleh wrap agar Row tak pernah overflow
                    // di layar sempit.
                    Flexible(
                      child: const Text(
                        'Belum punya akun? ',
                        style: TextStyle(fontSize: 15.5),
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.register),
                      child: const Text(
                        'Daftar',
                        style: TextStyle(
                          color: AppColors.terracotta,
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: _continueAsGuest,
                    child: const Text(
                      'Lihat resep tanpa masuk',
                      style: TextStyle(
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hasil alur "atur ulang kata sandi" mode lokal.
class _ResetCredentials {
  const _ResetCredentials(this.email, this.password);

  final String email;
  final String password;
}

/// Dialog mode daring: kirim tautan atur ulang ke email terdaftar.
///
/// Dibuat sebagai widget ber-State supaya controller miliknya dibuang pada
/// saat yang tepat — ketika dialog benar-benar dilepas dari pohon widget.
/// Membuangnya tepat setelah `showDialog` selesai membuat TextFormField
/// memakai controller yang sudah di-dispose selama animasi tutup dialog.
class _EmailResetDialog extends StatefulWidget {
  const _EmailResetDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_EmailResetDialog> createState() => _EmailResetDialogState();
}

class _EmailResetDialogState extends State<_EmailResetDialog> {
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lupa kata sandi?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Masukkan email terdaftar. Kami akan mengirim tautan untuk '
            'membuat kata sandi baru ke email tersebut.',
          ),
          const SizedBox(height: 14),
          DkTextField(
            controller: _email,
            label: 'Email',
            hint: 'nama@email.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _email.text.trim()),
          child: const Text('Kirim tautan'),
        ),
      ],
    );
  }
}

/// Dialog mode lokal: ganti kata sandi langsung di perangkat ini.
class _LocalResetDialog extends StatefulWidget {
  const _LocalResetDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_LocalResetDialog> createState() => _LocalResetDialogState();
}

class _LocalResetDialogState extends State<_LocalResetDialog> {
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Atur ulang kata sandi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Masukkan email terdaftar dan kata sandi baru Anda. '
            'Akun tersimpan di perangkat ini.',
          ),
          const SizedBox(height: 14),
          DkTextField(
            controller: _email,
            label: 'Email',
            hint: 'nama@email.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          DkTextField(
            controller: _password,
            label: 'Kata sandi baru',
            hint: 'Minimal 8 karakter',
            obscureText: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            _ResetCredentials(_email.text.trim(), _password.text),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
