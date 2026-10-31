import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../app/providers/auth_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/portion_calculator.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/dk_buttons.dart';
import '../../core/widgets/dk_chip.dart';
import '../../core/widgets/dk_food_image.dart';
import '../../core/widgets/dk_text_field.dart';
import '../../data/models/cooking_step.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_ingredient.dart';
import '../../data/models/recipe_region.dart';
import '../../data/repositories/recipe_repository.dart';

/// Form tulis resep (desain halaman ke-5): foto, judul, asal daerah,
/// waktu, bahan dinamis, langkah + timer, asal resep, simpan draf /
/// terbitkan dengan validasi, dan konfirmasi saat meninggalkan perubahan.
class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key, this.draft});

  /// Draf yang dilanjutkan, atau resep sendiri yang disunting.
  final Recipe? draft;

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _IngRow {
  _IngRow();

  final TextEditingController name = TextEditingController();
  final TextEditingController qty = TextEditingController();
  String unit = '';
  bool unscaled = false;
}

class _StepRow {
  _StepRow();

  final TextEditingController text = TextEditingController();
  bool hasTimer = false;
  final TextEditingController minutes = TextEditingController();
  final TextEditingController label = TextEditingController();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _origin = TextEditingController();
  final TextEditingController _prep = TextEditingController();
  final TextEditingController _cook = TextEditingController();
  final TextEditingController _servings = TextEditingController();

  RecipeRegion _region = RecipeRegion.jawa;
  bool _fromOther = false;
  String? _imagePath;
  bool _pickingImage = false;

  final List<_IngRow> _ingredients = [_IngRow()];
  final List<_StepRow> _steps = [_StepRow()];

  bool _dirty = false;
  bool _busy = false;
  Recipe? _editing;

  RecipeRepository get _repo => context.read<RecipeRepository>();
  AuthProvider get _auth => context.read<AuthProvider>();

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    if (draft != null) {
      _editing = draft;
      _title.text = draft.title;
      _origin.text = draft.origin;
      _region = draft.region;
      _prep.text = '${draft.prepMinutes}';
      _cook.text = '${draft.cookMinutes}';
      _servings.text = '${draft.baseServings}';
      _fromOther = !draft.isOwnRecipe;
      // Bawa apa adanya — baik path berkas lokal maupun URL daring — supaya
      // foto yang sudah ada tidak terhapus ketika resep disunting tanpa
      // memilih foto baru.
      _imagePath = draft.imageUrl.isEmpty ? null : draft.imageUrl;
      _ingredients
        ..clear()
        ..addAll([
          for (final ing in draft.ingredients)
            _IngRow()
              ..name.text = ing.name
              ..qty.text = ing.qty == 0
                  ? ''
                  : PortionCalculator.quantityText(ing.qty)
              ..unit = ing.unit
              ..unscaled = !ing.scalable,
        ]);
      _steps
        ..clear()
        ..addAll([
          for (final step in draft.steps)
            _StepRow()
              ..text.text = step.instruction
              ..hasTimer = step.hasTimer
              ..minutes.text = step.timerMinutes == null
                  ? ''
                  : '${step.timerMinutes}'
              ..label.text = step.timerLabel ?? '',
        ]);
      if (_ingredients.isEmpty) _ingredients.add(_IngRow());
      if (_steps.isEmpty) _steps.add(_StepRow());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _origin.dispose();
    _prep.dispose();
    _cook.dispose();
    _servings.dispose();
    for (final row in _ingredients) {
      row.name.dispose();
      row.qty.dispose();
    }
    for (final row in _steps) {
      row.text.dispose();
      row.minutes.dispose();
      row.label.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickImage() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) return;
      final persisted = await _repo.persistImage(
        picked.path,
        'recipe_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      setState(() {
        _imagePath = persisted ?? picked.path;
        _dirty = true;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat foto. Coba pilih ulang.')),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }
  // ---------- Bangun objek Recipe dari form ----------

  Recipe? _buildRecipe({required bool forPublish}) {
    final title = _title.text.trim();
    final origin = _origin.text.trim();
    final prep = int.tryParse(_prep.text.trim()) ?? 0;
    final cook = int.tryParse(_cook.text.trim()) ?? 0;
    final servings = int.tryParse(_servings.text.trim()) ?? 0;

    final ingredients = <RecipeIngredient>[];
    for (final row in _ingredients) {
      final name = row.name.text.trim();
      if (name.isEmpty) continue;
      final qty = double.tryParse(row.qty.text.replaceAll(',', '.')) ?? 0;
      final scalable = !row.unscaled && qty > 0;
      ingredients.add(
        RecipeIngredient(
          name: name,
          qty: scalable ? qty : 0,
          unit: scalable ? row.unit : '',
          scalable: scalable,
        ),
      );
    }

    final steps = <CookingStep>[];
    for (final row in _steps) {
      final text = row.text.text.trim();
      if (text.isEmpty) continue;
      final minutes = int.tryParse(row.minutes.text.trim());
      steps.add(
        CookingStep(
          instruction: text,
          timerMinutes: row.hasTimer && minutes != null && minutes > 0
              ? minutes
              : null,
          timerLabel: row.hasTimer && row.label.text.trim().isNotEmpty
              ? row.label.text.trim()
              : null,
        ),
      );
    }

    final id = _editing?.id ?? 'usr_${DateTime.now().millisecondsSinceEpoch}';
    final author = _auth.isLoggedIn ? _auth.user!.name : 'Tamu';

    if (forPublish) {
      final problems = <String>[];
      if (Validators.required(title, 'Judul') != null) {
        problems.add('Judul');
      }
      if (Validators.required(origin, 'Asal daerah') != null) {
        problems.add('Asal daerah');
      }
      if (prep <= 0 || cook <= 0 || servings <= 0) {
        problems.add('Waktu menyiapkan/memasak/porsi');
      }
      if (ingredients.isEmpty) problems.add('Minimal 1 bahan');
      if (steps.isEmpty) problems.add('Minimal 1 langkah');
      if (problems.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tidak bisa menerbitkan — periksa: ${problems.join(', ')}.',
            ),
          ),
        );
        return null;
      }
    } else if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draf butuh judul agar bisa dikenali di daftar draf.'),
        ),
      );
      return null;
    }

    return (_editing ??
            Recipe(
              id: id,
              title: '',
              origin: '',
              region: _region,
              authorName: author,
            ))
        .copyWith(
          id: id,
          title: title,
          origin: origin.isEmpty ? _region.label : origin,
          region: _region,
          authorName: _editing?.authorName ?? author,
          authorId: _auth.ownerId,
          imageUrl: _imagePath ?? '',
          prepMinutes: prep > 0 ? prep : 15,
          cookMinutes: cook > 0 ? cook : 45,
          baseServings: servings > 0 ? servings : 4,
          difficulty: _difficultyFor(cook),
          isOwnRecipe: !_fromOther,
          ingredients: ingredients,
          steps: steps,
          createdAt: _editing?.createdAt ?? DateTime.now(),
        );
  }

  RecipeDifficulty _difficultyFor(int cookMinutes) {
    if (cookMinutes <= 30) return RecipeDifficulty.mudah;
    if (cookMinutes <= 90) return RecipeDifficulty.sedang;
    return RecipeDifficulty.sulit;
  }

  Future<void> _saveDraft() async {
    final recipe = _buildRecipe(forPublish: false);
    if (recipe == null) return;
    setState(() => _busy = true);
    final saved = await _repo.saveDraft(recipe);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _dirty = false;
      _editing = saved;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Draf "${saved.title}" tersimpan. Lanjutkan kapan saja '
          'dari tab Profil → Draf Saya.',
        ),
      ),
    );
  }

  Future<void> _publish() async {
    final recipe = _buildRecipe(forPublish: true);
    if (recipe == null) return;
    setState(() => _busy = true);
    final published = await _repo.publish(recipe);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _dirty = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${published.title}" berhasil diterbitkan. '
          'Temukan di tab Profil → Resep Saya, dan di beranda.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text(
          'Ada perubahan yang belum disimpan. Simpan dulu ke draf atau '
          'lanjutkan keluar tanpa menyimpan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar tanpa menyimpan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Tetap di sini',
              style: TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    return ok ?? true;
  }

  Future<void> _onPrimary() async {
    final editingPublished = _editing != null && !(_editing?.isDraft ?? true);
    if (!editingPublished) {
      await _publish();
      return;
    }
    final recipe = _buildRecipe(forPublish: true);
    if (recipe == null) return;
    setState(() => _busy = true);
    await _repo.publish(recipe);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editingPublished = _editing != null && !(_editing?.isDraft ?? true);
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmLeave();
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing == null ? 'Tulis Resep' : 'Sunting Resep'),
        ),
        body: Form(
          key: _formKey,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 150),
            children: [
              _ImagePicker(
                imagePath: _imagePath,
                busy: _pickingImage,
                onPick: _pickImage,
                onRemove: () => setState(() => _imagePath = null),
              ),
              const SizedBox(height: 18),
              DkTextField(
                controller: _title,
                label: 'Judul',
                hint: 'Contoh: Rendang Minang',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 18),
              DkFieldLabel('Asal daerah'),
              DkTextField(
                controller: _origin,
                hint: 'Contoh: Sumatera Barat',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final region in RecipeRegion.values)
                    DkChip(
                      label: region.label,
                      selected: _region == region,
                      onTap: () => setState(() {
                        _region = region;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              DkFieldLabel('Waktu & porsi'),
              Row(
                children: [
                  Expanded(
                    child: DkTextField(
                      controller: _prep,
                      hint: 'Siap (mnt)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DkTextField(
                      controller: _cook,
                      hint: 'Masak (mnt)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DkTextField(
                      controller: _servings,
                      hint: 'Porsi',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _buildIngredients(),
              const SizedBox(height: 26),
              _buildSteps(),
              const SizedBox(height: 26),
              DkFieldLabel('ASAL RESEP'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  DkChip(
                    label: 'Resep sendiri',
                    selected: !_fromOther,
                    onTap: () => setState(() => _fromOther = false),
                  ),
                  DkChip(
                    label: 'Dari orang lain',
                    selected: _fromOther,
                    onTap: () => setState(() => _fromOther = true),
                  ),
                ],
              ),
              if (_fromOther) ...[
                const SizedBox(height: 8),
                const Text(
                  'Pastikan kamu punya izin membagikan resep pihak lain, '
                  'dan sebutkan sumbernya bila memungkinkan.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            12 + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(
                color: AppColors.line.withValues(alpha: 0.9),
                width: 1.1,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: DkOutlineButton(
                  label: 'Simpan draf',
                  onPressed: _busy ? null : _saveDraft,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: DkPrimaryButton(
                  label: editingPublished ? 'Simpan perubahan' : 'Terbitkan',
                  onPressed: _busy ? null : _onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Editor dinamis: bahan ----------

  void _addIngredient() {
    setState(() {
      _ingredients.add(_IngRow());
      _dirty = true;
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients[index].name.dispose();
      _ingredients[index].qty.dispose();
      _ingredients.removeAt(index);
      _dirty = true;
    });
  }

  Widget _buildIngredients() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DkFieldLabel('BAHAN'),
        for (var i = 0; i < _ingredients.length; i++) _ingredientCard(i),
        const SizedBox(height: 4),
        DkOutlineButton(label: '+ Tambah bahan', onPressed: _addIngredient),
      ],
    );
  }

  Widget _ingredientCard(int index) {
    final row = _ingredients[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.9),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DkTextField(
                  controller: row.qty,
                  hint: row.unscaled ? '—' : 'Qty',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  enabled: !row.unscaled,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  initialValue: row.unit,
                  isDense: true,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('-')),
                    for (final unit in AppConstants.ingredientUnits.skip(1))
                      DropdownMenuItem(value: unit, child: Text(unit)),
                  ],
                  onChanged: row.unscaled
                      ? null
                      : (value) => setState(() {
                          row.unit = value ?? '';
                          _dirty = true;
                        }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: DkTextField(controller: row.name, hint: 'Nama bahan'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                height: 26,
                width: 26,
                child: Checkbox(
                  value: row.unscaled,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.line, width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  onChanged: (value) => setState(() {
                    row.unscaled = value ?? false;
                    _dirty = true;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tak terukur (secukupnya)',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (_ingredients.length > 1)
                TextButton.icon(
                  onPressed: () => _removeIngredient(index),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Buang'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
            ],
          ),
        ],
      ),
    );
  }
  // ---------- Editor dinamis: langkah & timer ----------

  void _addStep() {
    setState(() {
      _steps.add(_StepRow());
      _dirty = true;
    });
  }

  void _removeStep(int index) {
    setState(() {
      _steps[index].text.dispose();
      _steps[index].minutes.dispose();
      _steps[index].label.dispose();
      _steps.removeAt(index);
      _dirty = true;
    });
  }

  Widget _buildSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DkFieldLabel('LANGKAH MEMASAK'),
        for (var i = 0; i < _steps.length; i++) _stepCard(i),
        const SizedBox(height: 4),
        DkOutlineButton(label: '+ Tambah langkah', onPressed: _addStep),
      ],
    );
  }

  Widget _stepCard(int index) {
    final row = _steps[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.9),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Instruksi',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              if (_steps.length > 1)
                TextButton.icon(
                  onPressed: () => _removeStep(index),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Buang'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
            ],
          ),
          DkTextField(
            controller: row.text,
            hint: 'Tulis instruksi langkah ini...',
            maxLines: 4,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                height: 26,
                width: 26,
                child: Checkbox(
                  value: row.hasTimer,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.line, width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  onChanged: (value) => setState(() {
                    row.hasTimer = value ?? false;
                    _dirty = true;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tambah timer untuk langkah ini',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            crossFadeState: row.hasTimer
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DkTextField(
                      controller: row.minutes,
                      hint: 'Menit',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 7,
                    child: DkTextField(
                      controller: row.label,
                      hint: 'Label timer (mis. merebus ayam)',
                    ),
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Pemilih foto resep: preview file lokal atau placeholder tambah foto.
class _ImagePicker extends StatelessWidget {
  const _ImagePicker({
    required this.imagePath,
    required this.busy,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final bool busy;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: busy ? null : onPick,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 190,
              width: double.infinity,
              child: imagePath == null || imagePath!.isEmpty
                  ? Container(
                      color: AppColors.surfacePressed,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 40,
                            color: AppColors.inkSoft.withValues(alpha: 0.85),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            busy
                                ? 'Memuat foto...'
                                : 'Ketuk untuk menambah foto',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkSoft.withValues(alpha: 0.95),
                            ),
                          ),
                        ],
                      ),
                    )
                  : DkFoodImage(
                      image: imagePath!,
                      borderRadius: 22,
                      iconSize: 56,
                    ),
            ),
          ),
        ),
        if (imagePath != null && imagePath!.isNotEmpty)
          Positioned(
            top: 10,
            right: 10,
            child: DkIconCircle(
              icon: Icons.delete_outline_rounded,
              onTap: onRemove,
            ),
          ),
      ],
    );
  }
}
