import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_recipe_card.dart';
import '../../core/widgets/dk_state_views.dart';
import '../../data/repositories/recipe_repository.dart';

/// Tab "Tersimpan": daftar resep yang disimpan pengguna.
/// Akun (daftar/masuk): tersimpan permanen di perangkat dan muncul
/// lagi setelah aplikasi ditutup. Mode tamu: hanya selama sesi
/// berjalan — hilang ketika aplikasi ditutup/di-restart.
class SavedRecipesScreen extends StatelessWidget {
  const SavedRecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RecipeRepository>();
    final saved = repo.savedRecipes;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 18, 24, 6),
            child: Text(
              'Tersimpan',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ),
          if (saved.isEmpty)
            const Expanded(
              child: DkEmptyView(
                icon: Icons.bookmark_border_rounded,
                title: 'Belum ada resep tersimpan',
                message: 'Sentuh ikon bookmark pada resep favoritmu untuk '
                    'menyimpannya. Masuk dengan akun agar tersimpan '
                    'permanen — daftar/masuk lewat tab Profil.',
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 130),
                itemCount: saved.length,
                separatorBuilder: (_, _) =>
                    const Divider(color: AppColors.lineSoft),
                itemBuilder: (context, i) => DkRecipeTile(recipe: saved[i]),
              ),
            ),
        ],
      ),
    );
  }
}