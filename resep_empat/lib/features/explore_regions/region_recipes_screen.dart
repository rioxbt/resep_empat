import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_recipe_card.dart';
import '../../core/widgets/dk_state_views.dart';
import '../../data/models/recipe_region.dart';
import '../../data/repositories/recipe_repository.dart';

/// Daftar resep milik satu wilayah besar atau provinsi/asal spesifik.
class RegionRecipesScreen extends StatelessWidget {
  const RegionRecipesScreen({super.key, required this.region, this.origin});

  final RecipeRegion region;
  final String? origin;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RecipeRepository>();
    final recipes = origin == null
        ? repo.byRegion(region)
        : repo.byOrigin(region, origin!);
    final title = origin ?? region.label;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
      body: recipes.isEmpty
          ? DkEmptyView(
              icon: Icons.travel_explore_rounded,
              title: origin == null
                  ? 'Belum ada resep untuk wilayah ini'
                  : 'Belum ada resep dari $origin',
              message: origin == null
                  ? 'Wilayah ini belum punya resep. Kamu bisa jadi '
                      'yang pertama menuliskannya setelah masuk.'
                  : 'Resep khas $origin belum tersedia. Kamu bisa jadi '
                      'yang pertama menuliskannya setelah masuk.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${recipes.length} resep',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (origin != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'wilayah ${region.label}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: recipes.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.lineSoft),
                    itemBuilder: (context, i) =>
                        DkRecipeTile(recipe: recipes[i]),
                  ),
                ),
              ],
            ),
    );
  }
}