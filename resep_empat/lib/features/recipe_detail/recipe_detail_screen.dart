import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../core/utils/portion_calculator.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_chip.dart';
import '../../core/widgets/dk_food_image.dart';
import '../../data/models/recipe.dart';
import '../../data/repositories/recipe_repository.dart';

/// Halaman detail resep — mengikuti desain halaman keempat PDF
/// (Soto Ayam Lamongan): foto besar, info ringkas, catatan,
/// daftar bahan dengan pengatur porsi, dan tombol Mulai Memasak.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late int _servings;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.baseServings;
  }

  void _changeServings(int delta) {
    final next = (_servings + delta).clamp(1, 50);
    if (next == _servings) return;
    setState(() => _servings = next);
  }

  Future<void> _toggleSave() async {
    await context.read<RecipeRepository>().toggleSaved(widget.recipe.id);
    if (!mounted) return;
    final saved = context.read<RecipeRepository>().isSaved(widget.recipe.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Resep disimpan. Lihat di tab Tersimpan.'
              : 'Resep dihapus dari daftar tersimpan.',
        ),
      ),
    );
  }

  void _startCooking() {
    Navigator.of(context).pushNamed(
      AppRoutes.cooking,
      arguments: CookingArgs(recipe: widget.recipe, servings: _servings),
    );
  }
  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final saved = context.watch<RecipeRepository>().isSaved(recipe.id);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderImage(
                    recipe: recipe,
                    saved: saved,
                    onSave: _toggleSave,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            DkRegionBadge('Khas ${recipe.origin}'),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Resep ${recipe.authorName}'
                                '${recipe.rating == null ? '' : ' · ${_ratingText(recipe)}'}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.inkSoft,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _StatsCard(recipe: recipe),
                        if (recipe.note != null && recipe.note!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _NoteRow(text: recipe.note!),
                        ],
                        const SizedBox(height: 26),
                        _ServingsHeader(
                          servings: _servings,
                          onChange: _changeServings,
                        ),
                        const SizedBox(height: 4),
                        _IngredientList(recipe: recipe, servings: _servings),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _BottomBar(saved: saved, onSave: _toggleSave, onStart: _startCooking),
        ],
      ),
    );
  }

  String _ratingText(Recipe recipe) {
    final rating = recipe.rating?.toStringAsFixed(1).replaceAll('.', ',');
    final count = recipe.reviewCount ?? 0;
    return '$rating ($count ulasan)';
  }
}

class _HeaderImage extends StatelessWidget {
  const _HeaderImage({
    required this.recipe,
    required this.saved,
    required this.onSave,
  });

  final Recipe recipe;
  final bool saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'recipe-image-${recipe.id}',
            child: DkFoodImage(
              image: recipe.imageUrl,
              borderRadius: 0,
              iconSize: 72,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DkPillButton(
                      label: 'Kembali',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    DkIconCircle(
                      icon: saved ? Icons.bookmark : Icons.bookmark_border,
                      active: saved,
                      onTap: onSave,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line, width: 1.2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _stat('Siap', FormatUtils.cookMinutes(recipe.prepMinutes)),
          _divider(),
          _stat('Masak', FormatUtils.cookMinutes(recipe.cookMinutes)),
          _divider(),
          _stat('Tingkat', recipe.difficulty.label),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1.2, height: 58, color: AppColors.line);

  Widget _stat(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Catatan penting dengan pill kuning "Perhatian" (sesuai desain).
class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.amber,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Perhatian',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Header "Bahan" dengan pengatur porsi (- 4 porsi +) sesuai desain.
class _ServingsHeader extends StatelessWidget {
  const _ServingsHeader({required this.servings, required this.onChange});

  final int servings;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Bahan',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        _StepperButton(icon: Icons.remove, onTap: () => onChange(-1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: Text(
              '$servings porsi',
              key: ValueKey<int>(servings),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ),
        _StepperButton(icon: Icons.add, onTap: () => onChange(1)),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.line, width: 1.3),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 22)),
      ),
    );
  }
}
/// Daftar bahan yang isinya dihitung ulang mengikuti porsi.
class _IngredientList extends StatelessWidget {
  const _IngredientList({required this.recipe, required this.servings});

  final Recipe recipe;
  final int servings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < recipe.ingredients.length; i++) ...[
          Builder(
            builder: (context) {
              final ing = recipe.ingredients[i];
              final label = PortionCalculator.label(
                ing,
                baseServings: recipe.baseServings,
                targetServings: servings,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 104,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          label,
                          key: ValueKey<String>(label),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ing.name,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (i != recipe.ingredients.length - 1)
            const Divider(color: AppColors.lineSoft),
        ],
      ],
    );
  }
}

/// Bottom bar: simpan resep + Mulai Memasak.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.saved,
    required this.onSave,
    required this.onStart,
  });

  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(
            color: AppColors.line.withValues(alpha: 0.85),
            width: 1.1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: DkOutlineButton(
              label: saved ? 'Tersimpan' : 'Simpan resep',
              leading: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                size: 20,
                color: saved ? AppColors.terracotta : AppColors.ink,
                fill: saved ? 1.0 : 0.0,
              ),
              onPressed: onSave,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: DkPrimaryButton(label: 'Mulai Memasak', onPressed: onStart),
          ),
        ],
      ),
    );
  }
}
