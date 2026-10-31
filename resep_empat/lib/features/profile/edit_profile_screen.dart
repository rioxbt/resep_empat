import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_logo.dart';
import '../../core/widgets/dk_text_field.dart';

/// Edit profil: nama, bio, (foto di form tulis resep terpisah —
/// di sini mencakup data teks akun; foto mengikuti penyimpanan lokal).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _bio;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name = TextEditingController(text: user?.name ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final error = await context.read<AuthProvider>().updateProfile(
          name: _name.text.trim(),
          bio: _bio.text.trim(),
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const DkLogo(fontSize: 22),
            const SizedBox(height: 20),
            DkTextField(
              controller: _name,
              label: 'Nama',
              hint: 'Nama tampilanmu',
              validator: Validators.name,
            ),
            const SizedBox(height: 20),
            DkTextField(
              controller: _bio,
              label: 'Bio',
              hint: 'Ceritakan gaya memasakmu...',
              maxLines: 4,
              maxLength: 160,
            ),
            const SizedBox(height: 26),
            DkPrimaryButton(
              label: 'Simpan perubahan',
              onPressed: _save,
              loading: _loading,
            ),
          ],
        ),
      ),
    );
  }
}