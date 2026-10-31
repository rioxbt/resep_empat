import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/recipe.dart';
import '../../data/repositories/recipe_repository.dart';
import '../theme/app_colors.dart';
import '../utils/format_utils.dart';
import 'dk_chip.dart';
import 'dk_food_image.dart';

/// Kartu resep list (desain beranda): foto kiri, judul, pill daerah,
/// meta waktu/kesulitan/pembuat, tombol bookmark oval di kanan.
class DkRecipeTile extends StatelessWidget {
  const DkRecipeTile({super.key, required this.recipe, this.showBookmark = true});

  final Recipe recipe;
  final bool showBookmark;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed('/recipe', arguments: recipe),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Hero(
              tag: 'recipe-image-${recipe.id}',
              child: SizedBox(
                width: 92,
                height: 92,
                child: DkFoodImage(image: recipe.imageUrl),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 7),
                  DkRegionBadge(recipe.origin),
                  const SizedBox(height: 7),
                  Text(
                    '${FormatUtils.cookMinutes(recipe.cookMinutes)} · '
                    '${recipe.difficulty.label} · ${recipe.authorName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (showBookmark)
              Selector<RecipeRepository, bool>(
                selector: (_, repo) => repo.isSaved(recipe.id),
                builder: (context, saved, _) =>
                    _BookmarkPill(saved: saved, recipeId: recipe.id),
              ),
          ],
        ),
      ),
    );
  }
}
class _BookmarkPill extends StatelessWidget {
  const _BookmarkPill({required this.saved, required this.recipeId});

  final bool saved;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<RecipeRepository>().toggleSaved(recipeId),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: saved ? 1.06 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 46,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: saved
                ? AppColors.amber.withValues(alpha: 0.25)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.line.withValues(alpha: saved ? 0 : 1),
              width: 1.3,
            ),
          ),
          child: Icon(
            saved ? Icons.bookmark : Icons.bookmark_border,
            size: 24,
            color: AppColors.ink,
            fill: saved ? 1.0 : 0.0,
          ),
        ),
      ),
    );
  }
}

/// Kartu vertikal untuk layar lebar (grid tablet).
class DkRecipeGridCard extends StatelessWidget {
  const DkRecipeGridCard({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<RecipeRepository, bool>(
      (repo) => repo.isSaved(recipe.id),
    );
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.line, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () =>
            Navigator.of(context).pushNamed('/recipe', arguments: recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DkFoodImage(
                      image: recipe.imageUrl,
                      borderRadius: 22,
                      iconSize: 48,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _BookmarkPill(saved: saved, recipeId: recipe.id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DkRegionBadge(recipe.origin),
                  const SizedBox(height: 6),
                  Text(
                    '${FormatUtils.cookMinutes(recipe.cookMinutes)} · '
                    '${recipe.difficulty.label} · ${recipe.authorName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}