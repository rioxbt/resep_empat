import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_chip.dart';
import '../../core/widgets/dk_recipe_card.dart';
import '../../core/widgets/dk_search_field.dart';
import '../../core/widgets/dk_state_views.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_region.dart';
import '../../data/repositories/recipe_repository.dart';

/// Halaman pencarian + filter (wilayah, kesulitan, waktu) — bagian D.
/// Pencarian mencocokkan nama resep, bahan, asal daerah, dan pembuat.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _query = TextEditingController();
  RecipeRegion? _region;
  RecipeDifficulty? _difficulty;
  int? _maxTotalMinutes;

  @override
  void initState() {
    super.initState();
    _query.text = widget.initialQuery;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool get _hasFilter =>
      _region != null || _difficulty != null || _maxTotalMinutes != null;

  void _clearFilters() {
    setState(() {
      _region = null;
      _difficulty = null;
      _maxTotalMinutes = null;
    });
  }

  Future<void> _openFilterSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _FilterSheet(
        region: _region,
        difficulty: _difficulty,
        maxTotalMinutes: _maxTotalMinutes,
        onApply: (region, difficulty, maxMinutes) {
          setState(() {
            _region = region;
            _difficulty = difficulty;
            _maxTotalMinutes = maxMinutes;
          });
          Navigator.of(sheetContext).pop();
        },
        onClear: () {
          _clearFilters();
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RecipeRepository>();
    final results = repo.search(
      query: _query.text,
      region: _region,
      difficulty: _difficulty,
      maxTotalMinutes: _maxTotalMinutes,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Resep'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: DkSearchField(
              controller: _query,
              hint: 'Cari resep, bahan, atau daerah...',
              autofocus: widget.initialQuery.isEmpty,
              onChanged: (_) => setState(() {}),
              showClear: _query.text.isNotEmpty,
              onClear: () {
                _query.clear();
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                DkChip(
                  label: _filterLabel,
                  selected: _hasFilter,
                  onTap: _openFilterSheet,
                ),
                if (_hasFilter) ...[
                  const SizedBox(width: 10),
                  DkChip(
                    label: 'Hapus filter',
                    selected: false,
                    onTap: _clearFilters,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: results.isEmpty
                ? DkEmptyView(
                    icon: Icons.no_meals_outlined,
                    title: 'Tidak ada resep yang cocok',
                    message: _hasFilter
                        ? 'Coba longgarkan filter, atau ganti kata kunci '
                            'pencarianmu.'
                        : 'Coba kata kunci lain — nama resep, bahan yang '
                            'ada di kulkas, atau nama daerah.',
                    actionLabel: _hasFilter ? 'Hapus semua filter' : null,
                    onAction: _hasFilter ? _clearFilters : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.lineSoft),
                    itemBuilder: (context, i) =>
                        DkRecipeTile(recipe: results[i]),
                  ),
          ),
        ],
      ),
    );
  }

  String get _filterLabel {
    final parts = <String>[];
    if (_region != null) parts.add(_region!.label);
    if (_difficulty != null) parts.add(_difficulty!.label);
    if (_maxTotalMinutes != null) parts.add('≤ $_maxTotalMinutes mnt');
    return parts.isEmpty ? 'Filter: daerah · kesulitan · waktu' : parts.join(' · ');
  }
}
/// Panel filter dalam modal bottom sheet.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.onApply,
    required this.onClear,
    this.region,
    this.difficulty,
    this.maxTotalMinutes,
  });

  final RecipeRegion? region;
  final RecipeDifficulty? difficulty;
  final int? maxTotalMinutes;
  final void Function(RecipeRegion?, RecipeDifficulty?, int?) onApply;
  final VoidCallback onClear;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late RecipeRegion? _region = widget.region;
  late RecipeDifficulty? _difficulty = widget.difficulty;
  late int? _maxMinutes = widget.maxTotalMinutes;

  static const List<(int, String)> _timeOptions = [
    (30, 'Cepat (≤ 30 mnt)'),
    (60, 'Sedang (≤ 60 mnt)'),
    (120, 'Panjang (≤ 2 jam)'),
    (600, 'Santai (tanpa batas ketat)'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DAERAH', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final region in RecipeRegion.values)
                  DkChip(
                    label: region.label,
                    selected: _region == region,
                    onTap: () => setState(() =>
                        _region = _region == region ? null : region),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('TINGKAT KESULITAN', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final d in RecipeDifficulty.values)
                  DkChip(
                    label: d.label,
                    selected: _difficulty == d,
                    onTap: () => setState(() =>
                        _difficulty = _difficulty == d ? null : d),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('WAKTU MASAK MAKSIMAL', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (minutes, label) in _timeOptions)
                  DkChip(
                    label: label,
                    selected: _maxMinutes == minutes,
                    onTap: () => setState(() =>
                        _maxMinutes = _maxMinutes == minutes ? null : minutes),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: DkOutlineButton(label: 'Reset', onPressed: widget.onClear),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DkPrimaryButton(
                    label: 'Terapkan',
                    onPressed: () =>
                        widget.onApply(_region, _difficulty, _maxMinutes),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}