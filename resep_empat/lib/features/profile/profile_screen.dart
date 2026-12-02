import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_avatar.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_dialogs.dart';
import '../../data/repositories/recipe_repository.dart';

/// Tab "Profil": tamu atau akun terlogged.
/// - Tamu: ajakan masuk/daftar + penjelasan mode tamu.
/// - Akun: avatar, data profil, "Resep Saya", "Draf Saya", keluar.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final repo = context.watch<RecipeRepository>();
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 130),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profil',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 20),
            if (!auth.isLoggedIn)
              _GuestCard(auth: auth)
            else ...[
              _AccountHeader(auth: auth),
              const SizedBox(height: 22),
              const _SectionLabel('RESEP SAYA'),
              const SizedBox(height: 10),
              _MyRecipesSection(repo: repo),
              const SizedBox(height: 22),
              const _SectionLabel('DRAF SAYA'),
              const SizedBox(height: 10),
              _MyDraftsSection(repo: repo),
              const SizedBox(height: 22),
              const _SectionLabel('PENGATURAN AKUN'),
              const SizedBox(height: 10),
              _SettingsCard(auth: auth),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: AppColors.ink,
      ),
    );
  }
}
class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.amber,
              shape: BoxShape.circle,
            ),
            child: Text(
              auth.isGuest ? 'G' : 'D',
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            auth.isGuest
                ? 'Kamu sedang menjelajah sebagai tamu'
                : 'Yuk gabung ke ResepEmpat',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tamu tetap bisa mencari, membaca detail, memasak dengan '
            'timer, dan menyimpan resep secara lokal. Untuk menulis, '
            'menerbitkan, dan mengelola resep, masuk dulu ya.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: DkPrimaryButton(
                  label: 'Masuk',
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.login),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DkOutlineButton(
                  label: 'Daftar',
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.register),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    final user = auth.user!;
    return Row(
      children: [
        DkAvatar(imagePath: user.photoPath, initial: user.initial),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                user.email,
                style: const TextStyle(fontSize: 13.5, color: AppColors.inkSoft),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                user.bio.isEmpty ? 'Sahabat dapur' : user.bio,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
        DkPillButton(
          label: 'Edit',
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
        ),
      ],
    );
  }
}
class _MyRecipesSection extends StatelessWidget {
  const _MyRecipesSection({required this.repo});

  final RecipeRepository repo;

  @override
  Widget build(BuildContext context) {
    final mine = repo.myRecipes;
    if (mine.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line, width: 1.2),
          borderRadius: BorderRadius.circular(18),
          color: AppColors.surface,
        ),
        child: Row(
          children: [
            const Icon(Icons.soup_kitchen_outlined, size: 26, color: AppColors.amber),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Belum ada resep terbitanmu. Yuk tulis yang pertama!',
                style: TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
            const SizedBox(width: 12),
            DkPillButton(
              label: '+ Tulis',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.create),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final recipe in mine)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tayang untuk semua pengunjung aplikasi',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.inkSoft.withValues(alpha: 0.95),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.recipe, arguments: recipe),
                  child: const Text('Lihat'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.create, arguments: recipe),
                  child: const Text('Sunting'),
                ),
                TextButton(
                  onPressed: () => _confirmDelete(context, recipe.id, recipe.title),
                  child: const Text(
                    'Hapus',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String title,
  ) async {
    final ok = await showDkConfirmDialog(
      context,
      title: 'Hapus resep "$title"?',
      message: 'Resep yang dihapus tidak bisa dikembalikan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (ok && context.mounted) {
      await context.read<RecipeRepository>().deleteRecipe(id);
    }
  }
}
class _MyDraftsSection extends StatelessWidget {
  const _MyDraftsSection({required this.repo});

  final RecipeRepository repo;

  @override
  Widget build(BuildContext context) {
    final drafts = repo.myDrafts;
    if (drafts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line, width: 1.2),
          borderRadius: BorderRadius.circular(18),
          color: AppColors.surface,
        ),
        child: const Text(
          'Tidak ada draf. Draf tersimpan saat kamu memilih '
          '"Simpan draf" pada form tulis resep.',
          style: TextStyle(fontSize: 14, height: 1.45),
        ),
      );
    }
    return Column(
      children: [
        for (final draft in drafts)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Draf',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    draft.title.isEmpty ? '(Tanpa judul)' : draft.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.create, arguments: draft),
                  child: const Text('Lanjutkan'),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<RecipeRepository>().deleteDraft(draft.id),
                  child: const Text(
                    'Buang',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    // Kartu pengaturan memakai Material (bukan Container berwarna) sebagai
    // induk ListTile. Container berwarna di antara ListTile dan Material
    // memicu assert "ListTile background color or ink splashes may be
    // invisible" pada Flutter 3.4x dan menyembunyikan efek ripple; dengan
    // Material + shape, latar dan border tetap sama tetapi splash terlihat.
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line, width: 1.2),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text(
              'Tentang aplikasi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'ResepEmpat v1.0 — penyimpanan lokal, tanpa iklan.',
              style: TextStyle(fontSize: 13),
            ),
            onTap: () => showDkInfoDialog(
              context,
              title: 'ResepEmpat',
              message: 'ResepEmpat adalah aplikasi sosial resep masakan '
                  'Indonesia. Data akun, resep, draf, dan daftar tersimpan '
                  'disimpan lokal di perangkat ini. Kontribusi resep '
                  'lintas pengguna dan ulasan akan aktif setelah backend '
                  'tersambung.',
            ),
          ),
          const Divider(height: 1, color: AppColors.lineSoft),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text(
              'Keluar',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
            onTap: () async {
              final ok = await showDkConfirmDialog(
                context,
                title: 'Keluar dari akun?',
                message: 'Kamu tetap bisa menjelajah sebagai tamu '
                    'setelah keluar.',
                confirmLabel: 'Keluar',
                destructive: true,
              );
              if (ok && context.mounted) {
                await context.read<AuthProvider>().signOut();
              }
            },
          ),
        ],
      ),
    );
  }
}