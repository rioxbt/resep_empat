import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_chip.dart';
import '../../core/widgets/dk_logo.dart';
import '../../core/widgets/dk_recipe_card.dart';
import '../../core/widgets/dk_search_field.dart';
import '../../core/widgets/dk_state_views.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_region.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../app/providers/auth_provider.dart';
import '../search/search_screen.dart';

/// Beranda "Jelajah Nusantara": header sapaan, pencarian, chip wilayah,
/// dan daftar resep yang aktif mengikuti filter.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  RecipeRegion? _selectedRegion;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // Simulasi muat data awal agar kondisi loading terlihat alami.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RecipeRepository>();
    final auth = context.watch<AuthProvider>();
    final recipes = _selectedRegion == null
        ? repo.publishedRecipes
        : repo.byRegion(_selectedRegion!);
    final firstName = auth.isLoggedIn
        ? auth.user!.name.split(' ').first
        : (auth.isGuest ? 'Tamu' : 'Sahabat Dapur');

    final wide = MediaQuery.sizeOf(context).width > 620;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.terracotta,
        onRefresh: () async {
          setState(() => _loading = true);
          await Future.delayed(const Duration(milliseconds: 400));
          if (mounted) setState(() => _loading = false);
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              sliver: SliverToBoxAdapter(
                child: _Header(firstName: firstName),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: DkSearchField(
                  hint: 'Cari resep atau bahan di kulkas',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                  showClear: false,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.only(top: 22, left: 24),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'JELAJAH NUSANTARA',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _RegionChips(
                selected: _selectedRegion,
                onSelect: (region) => setState(() => _selectedRegion = region),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 6, 24, 120),
              sliver: _RecipeList(
                loading: _loading || !repo.isLoaded,
                recipes: recipes,
                wide: wide,
                onResetFilter: _selectedRegion == null
                    ? null
                    : () => setState(() => _selectedRegion = null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final initial = auth.isLoggedIn
        ? auth.user!.initial
        : (auth.isGuest ? 'G' : 'D');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DkLogo(fontSize: 26),
              const SizedBox(height: 4),
              Text(
                auth.isLoggedIn
                    ? 'Selamat memasak, $firstName'
                    : auth.isGuest
                        ? 'Hai $firstName! Mau masak apa hari ini?'
                        : 'Masuk untuk menyimpan resep favoritmu',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.amber,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              if (auth.isLoggedIn) {
                Navigator.of(context).pushNamed(AppRoutes.editProfile);
              } else {
                Navigator.of(context).pushNamed(AppRoutes.login);
              }
            },
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegionChips extends StatelessWidget {
  const _RegionChips({required this.selected, required this.onSelect});

  final RecipeRegion? selected;
  final ValueChanged<RecipeRegion?> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = <RecipeRegion?>[null, ...RecipeRegion.values];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final region = options[i];
          return DkChip(
            label: region?.label ?? 'Semua daerah',
            selected: selected == region,
            onTap: () => onSelect(region),
          );
        },
      ),
    );
  }
}

class _RecipeList extends StatelessWidget {
  const _RecipeList({
    required this.loading,
    required this.recipes,
    required this.wide,
    this.onResetFilter,
  });

  final bool loading;
  final List<Recipe> recipes;
  final bool wide;
  final VoidCallback? onResetFilter;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SliverToBoxAdapter(child: _buildSkeleton());
    }
    if (recipes.isEmpty) {
      return SliverToBoxAdapter(
        child: DkEmptyView(
          icon: Icons.soup_kitchen_outlined,
          title: 'Belum ada resep di wilayah ini',
          message: 'Coba pilih wilayah lain, atau lihat semua daerah untuk '
              'menemukan lebih banyak resep rumahan.',
          actionLabel:
              onResetFilter == null ? null : 'Lihat semua daerah',
          onAction: onResetFilter,
        ),
      );
    }
    if (wide) {
      return SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 340,
          mainAxisExtent: 300,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) => DkRecipeGridCard(recipe: recipes[i]),
          childCount: recipes.length,
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          if (i.isOdd) {
            return const Divider(color: AppColors.lineSoft);
          }
          final index = i ~/ 2;
          return DkRecipeTile(recipe: recipes[index]);
        },
        childCount: recipes.length * 2 - 1,
      ),
    );
  }

  Widget _buildSkeleton() {
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, top: 8),
            child: Row(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: AppColors.surfacePressed,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bar(width: 150),
                      SizedBox(height: 10),
                      _Bar(width: 90),
                      SizedBox(height: 10),
                      _Bar(width: 120),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.surfacePressed,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}