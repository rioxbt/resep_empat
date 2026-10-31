import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_search_field.dart';
import '../../core/widgets/dk_state_views.dart';
import '../../data/models/recipe_region.dart';
import '../../data/repositories/recipe_repository.dart';
import '../search/search_screen.dart';

/// Tab "Jelajah Nusantara" — judul besar, pencarian, dan kartu wilayah
/// yang dapat diperluas. Setiap kartu memuat **seluruh provinsi** di
/// wilayahnya; provinsi yang sudah punya resep disorot amber + badge jumlah.
class RegionsScreen extends StatelessWidget {
  const RegionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RecipeRepository>();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 130),
        children: [
          const Text(
            'Jelajah Nusantara',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Resep khas dari Sabang sampai Merauke — jelajahi per '
            'provinsi di 6 wilayah besar.',
            style: TextStyle(
              fontSize: 14.5,
              height: 1.5,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 18),
          DkSearchField(
            hint: 'Cari daerah atau masakan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          const SizedBox(height: 20),
          if (!repo.isLoaded)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: DkLoadingView(),
            )
          else
            for (final region in RecipeRegion.values)
              _RegionCard(
                region: region,
                recipeCount: repo.byRegion(region).length,
                countByOrigin: {
                  for (final origin in repo.originsIn(region))
                    origin: repo.byOrigin(region, origin).length,
                },
              ),
        ],
      ),
    );
  }
}

/// Ikon representatif tiap wilayah besar.
IconData _regionIcon(RecipeRegion region) {
  switch (region) {
    case RecipeRegion.sumatera:
      return Icons.forest_rounded;
    case RecipeRegion.jawa:
      return Icons.rice_bowl_rounded;
    case RecipeRegion.baliNusra:
      return Icons.beach_access_rounded;
    case RecipeRegion.kalimantan:
      return Icons.water_rounded;
    case RecipeRegion.sulawesi:
      return Icons.terrain_rounded;
    case RecipeRegion.malukuPapua:
      return Icons.sailing_rounded;
  }
}

/// Kartu satu wilayah: ikon, nama, pill jumlah resep, deskripsi, dan
/// daftar lengkap provinsi dalam Wrap chip (dapat diperluas).
class _RegionCard extends StatefulWidget {
  const _RegionCard({
    required this.region,
    required this.recipeCount,
    required this.countByOrigin,
  });

  final RecipeRegion region;
  final int recipeCount;
  final Map<String, int> countByOrigin;

  @override
  State<_RegionCard> createState() => _RegionCardState();
}

class _RegionCardState extends State<_RegionCard> {
  bool _expanded = false;

  /// Provinsi dengan resep di depan (terurut nama), sisanya setelahnya.
  List<String> get _orderedProvinces {
    final provinces = [...provincesByRegion[widget.region] ?? <String>[]];
    int countOf(String p) => widget.countByOrigin[p] ?? 0;
    provinces.sort((a, b) {
      final ca = countOf(a);
      final cb = countOf(b);
      if (ca > 0 && cb <= 0) return -1;
      if (cb > 0 && ca <= 0) return 1;
      return a.compareTo(b);
    });
    return provinces;
  }

  @override
  Widget build(BuildContext context) {
    final description = regionDescriptions[widget.region] ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.line, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 14, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.line, width: 1.1),
                      ),
                      child: Icon(
                        _regionIcon(widget.region),
                        color: AppColors.terracotta,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.region.label,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.8,
                              height: 1.35,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _RecipeCountPill(count: widget.recipeCount),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 26,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 180),
              crossFadeState: _expanded
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: AppColors.lineSoft, height: 1),
                    const SizedBox(height: 12),
                    const Text(
                      'PROVINSI',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final province in _orderedProvinces)
                          _ProvinceChip(
                            label: province,
                            count: widget.countByOrigin[province] ?? 0,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.regionRecipes,
                              arguments: RegionArgs(
                                region: widget.region,
                                origin: province,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (widget.recipeCount > 0) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed(
                            AppRoutes.regionRecipes,
                            arguments: RegionArgs(region: widget.region),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.terracotta,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            'Lihat semua ${widget.recipeCount} resep '
                            '${widget.region.label}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              secondChild: const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill kecil jumlah resep (amber bila ada, netral bila kosong).
class _RecipeCountPill extends StatelessWidget {
  const _RecipeCountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: count > 0 ? AppColors.amber : AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: count > 0 ? Colors.transparent : AppColors.line,
          width: 1.1,
        ),
      ),
      child: Text(
        '$count resep',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: count > 0 ? AppColors.ink : AppColors.inkSoft,
        ),
      ),
    );
  }
}

/// Chip provinsi: berisi resep = amber dengan badge jumlah;
/// belum ada = outline lembut (tetap bisa dibuka → ajakan menulis).
class _ProvinceChip extends StatelessWidget {
  const _ProvinceChip({
    required this.label,
    required this.count,
    required this.onTap,
  });

  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasRecipes = count > 0;
    return Material(
      color: hasRecipes ? AppColors.amber : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: hasRecipes ? Colors.transparent : AppColors.line,
          width: 1.2,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: hasRecipes ? FontWeight.w800 : FontWeight.w600,
                  color: hasRecipes ? AppColors.ink : AppColors.inkSoft,
                ),
              ),
              if (hasRecipes) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}