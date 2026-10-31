import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_logo.dart';
import '../../core/widgets/dk_text_field.dart';

/// Halaman daftar akun dengan validasi lengkap.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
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
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Setelah pendaftaran sukses (status loggedIn), tutup semua route
  /// auth yang menumpuk agar langsung tampil shell utama di bawahnya.
  void _onAuthChanged() {
    final provider = _auth;
    if (provider == null) return;
    final status = provider.status;
    if (status == _lastHandledStatus) return;
    _lastHandledStatus = status;
    if (status == AuthStatus.loggedIn) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
    }
  }

  String? _confirmValidator(String? value) {
    if (value == null || value.isEmpty) return 'Konfirmasi kata sandi kosong.';
    if (value != _password.text) return 'Konfirmasi tidak sama dengan kata sandi.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final error = await context.read<AuthProvider>().register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selamat datang di ResepEmpat, ${_name.text.trim()}!')),
      );
      // Tutup seluruh route auth yang menumpuk (mis. MainShell + login +
      // register) agar langsung tampil shell utama. Aman bila register
      // adalah halaman root (canPop == false → tidak melakukan apa pun).
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DkPillButton(
                      label: 'Kembali',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                DkLogo(fontSize: 40),
                const SizedBox(height: 10),
                const Text(
                  'Buat akun untuk mulai menulis resep dan menyimpan '
                  'resep favoritmu.',
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.45,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 30),
                DkTextField(
                  controller: _name,
                  label: 'Nama',
                  hint: 'Contoh: Ratna',
                  textInputAction: TextInputAction.next,
                  validator: Validators.name,
                ),
                const SizedBox(height: 20),
                DkTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
                const SizedBox(height: 20),
                DkTextField(
                  controller: _password,
                  label: 'Kata sandi',
                  hint: 'Minimal 8 karakter',
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                ),
                const SizedBox(height: 20),
                DkTextField(
                  controller: _confirm,
                  label: 'Ulangi kata sandi',
                  hint: 'Ketik ulang kata sandi',
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: _confirmValidator,
                ),
                const SizedBox(height: 30),
                DkPrimaryButton(
                  label: 'Daftar',
                  onPressed: _submit,
                  loading: _loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}