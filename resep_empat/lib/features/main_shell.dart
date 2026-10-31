import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../app/providers/home_tab_provider.dart';
import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import 'explore_regions/regions_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'saved_recipes/saved_recipes_screen.dart';

/// Kerangka utama: 5 sel sama lebar — Beranda, Jelajah, tombol "+ Tulis"
/// (tengah), Tersimpan, Profil. IndexedStack menjaga agar pindah tab
/// tidak mereset halaman. Tab aktif disimpan di HomeTabProvider agar
/// bisa di-reset dari luar shell (mis. klik tamu di halaman login).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<String> _labels = [
    'Beranda',
    'Jelajah',
    'Tersimpan',
    'Profil',
  ];

  /// _openCreate murni untuk aksi tombol "+ Tulis".
  Future<void> _openCreate(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      final goLogin = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Masuk dulu, yuk'),
          content: const Text(
            'Menulis resep perlu akun agar karyamu tersimpan dan bisa '
            'dikelola. Masuk atau daftar dulu, atau lanjut menjelajah '
            'resep sebagai tamu.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Nanti saja'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Masuk / Daftar',
                style: TextStyle(
                  color: AppColors.terracotta,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
      if (goLogin == true && context.mounted) {
        await Navigator.of(context).pushNamed(AppRoutes.login);
      }
      return;
    }
    await Navigator.of(context).pushNamed(AppRoutes.create);
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<HomeTabProvider>();
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: tab.index,
        children: const [
          HomeScreen(),
          RegionsScreen(),
          SavedRecipesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _DkBottomNav(
        index: tab.index,
        labels: _labels,
        onTap: tab.go,
        onWrite: () => _openCreate(context),
      ),
    );
  }
}
/// Bawah navigasi: 5 sel sama lebar (4 label + tombol "+ Tulis" di tengah).
/// Label & tombol selalu satu baris (FittedBox) di semua lebar layar.
class _DkBottomNav extends StatelessWidget {
  const _DkBottomNav({
    required this.index,
    required this.labels,
    required this.onTap,
    required this.onWrite,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onTap;

  /// Aksi tombol "+ Tulis" (terpisah dari indeks tab).
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final cellCount = labels.length + 1; // 4 label + 1 tombol = 5 sel
    final midCell = cellCount ~/ 2; // tombol tepat di tengah (sel ke-3)
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line, width: 1.2),
      ),
      child: Row(
        children: [
          // 5 sel sama lebar Beranda..Profil dengan tombol di tengah;
          // indeks label dipetakan melewati sel tombol.
          for (var i = 0; i < cellCount; i++)
            Expanded(
              child: i == midCell
                  ? _WriteButton(onTap: onWrite)
                  : _NavLabel(
                      label: labels[i < midCell ? i : i - 1],
                      active: index == (i < midCell ? i : i - 1),
                      onTap: () => onTap(i < midCell ? i : i - 1),
                    ),
            ),
        ],
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.inkSoft;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1),
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 3.5,
            width: active ? 34 : 0,
            decoration: BoxDecoration(
              color: AppColors.amber,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _WriteButton extends StatelessWidget {
  const _WriteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      // heightFactor: 1 mencegah sel mengisi seluruh tinggi slot
      // bottomNavigationBar (bug: navContainer jadi full-screen).
      heightFactor: 1,
      // FittedBox menjaga "+ Tulis" selalu 1 baris di sel mana pun
      // (layar 360dp hingga desktop), menyusut bila sempit, tak pernah wrap.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Material(
          color: AppColors.amber,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Text(
                '+ Tulis',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}