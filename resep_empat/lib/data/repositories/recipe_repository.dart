import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/utils/portion_calculator.dart';
import '../models/cooking_step.dart';
import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';
import '../models/recipe_region.dart';
import '../seed/seed_recipes.dart';
import '../services/local_database.dart';

/// Satu pintu data resep untuk seluruh aplikasi: data awal (seed),
/// resep terbitan pengguna, draf, dan resep tersimpan.
///
/// Berperan sebagai satu-satunya sumber kebenaran (ChangeNotifier) sehingga
/// perubahan status simpan/draf langsung tercermin di semua halaman.
/// Nanti dapat diganti/dilengkapi sumber API tanpa mengubah UI.
class RecipeRepository extends ChangeNotifier {
  RecipeRepository(this._db);

  final LocalDatabase _db;

  static const String guestId = 'guest';

  List<Recipe> _userRecipes = [];
  List<Recipe> _drafts = [];
  Set<String> _savedIds = {};
  String _ownerId = guestId;
  bool _isLoadedForOwner = false;

  bool get isLoaded => _isLoadedForOwner;
  String get ownerId => _ownerId;

  String get _userRecipeKey => 'user_recipes_$_ownerId';
  String get _draftKey => 'drafts_$_ownerId';
  String get _savedKey => 'saved_$_ownerId';

  Future<void> setOwner(String ownerId) async {
    if (_ownerId == ownerId && _isLoadedForOwner) return;
    _ownerId = ownerId;
    if (ownerId == guestId) {
      // Tamu: simpanan resep hanya berlaku selama sesi ini — tidak
      // dibaca dari disk dan tidak diwarisi dari run sebelumnya.
      // Sisa simpanan tamu lama juga dibersihkan.
      _savedIds = {};
      unawaited(_db.writeJson(_savedKey, const []));
    } else {
      _savedIds =
          (await _loadList(_savedKey)).map((e) => e.toString()).toSet();
    }
    _drafts = await _loadRecipes(_draftKey);
    _userRecipes = await _loadRecipes(_userRecipeKey);
    _isLoadedForOwner = true;
    notifyListeners();
  }

  Future<List<Object?>> _loadList(String key) async {
    final raw = await _db.readJson(key);
    if (raw is! List) return const [];
    return raw;
  }

  Future<List<Recipe>> _loadRecipes(String key) async {
    final raw = await _loadList(key);
    return raw
        .map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _persistRecipes(String key, List<Recipe> recipes) {
    return _db.writeJson(key, recipes.map((r) => r.toJson()).toList());
  }

  Future<void> _persistSaved() {
    // Tamu: simpanan tidak ditulis ke disk — hilang saat aplikasi
    // ditutup. Hanya pengguna akun (daftar/masuk) yang permanen.
    if (_ownerId == guestId) return Future.value();
    return _db.writeJson(_savedKey, _savedIds.toList());
  }

  // ---------- Query ----------

  /// Resep yang dipublikasikan (seed + milik pengguna).
  List<Recipe> get publishedRecipes => [
        ...seedRecipes,
        ..._userRecipes.where((r) => !r.isDraft),
      ];

  Recipe? byId(String id) {
    for (final r in publishedRecipes) {
      if (r.id == id) return r;
    }
    for (final r in _drafts) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<Recipe> byRegion(RecipeRegion region) =>
      publishedRecipes.where((r) => r.region == region).toList();

  /// Provinsi/asal spesifik yang benar-benar tersedia di suatu wilayah.
  List<String> originsIn(RecipeRegion region) {
    final origins = byRegion(region).map((r) => r.origin).toSet().toList();
    origins.sort();
    return origins;
  }

  List<Recipe> byOrigin(RecipeRegion region, String origin) =>
      byRegion(region).where((r) => r.origin == origin).toList();

  /// Pencarian resep: nama resep, bahan, asal daerah, atau pembuat.
  List<Recipe> search({
    String query = '',
    RecipeRegion? region,
    RecipeDifficulty? difficulty,
    int? maxTotalMinutes,
  }) {
    final q = query.trim().toLowerCase();
    return publishedRecipes.where((r) {
      if (region != null && r.region != region) return false;
      if (difficulty != null && r.difficulty != difficulty) return false;
      if (maxTotalMinutes != null && r.totalMinutes > maxTotalMinutes) {
        return false;
      }
      if (q.isEmpty) return true;
      final inTitle = r.title.toLowerCase().contains(q);
      final inOrigin = r.origin.toLowerCase().contains(q);
      final inAuthor = r.authorName.toLowerCase().contains(q);
      final inIngredients =
          r.ingredients.any((i) => i.name.toLowerCase().contains(q));
      return inTitle || inOrigin || inAuthor || inIngredients;
    }).toList();
  }

  // ---------- Resep tersimpan ----------

  bool isSaved(String id) => _savedIds.contains(id);

  List<Recipe> get savedRecipes =>
      publishedRecipes.where((r) => _savedIds.contains(r.id)).toList();

  Future<void> toggleSaved(String id) async {
    if (_savedIds.contains(id)) {
      _savedIds.remove(id);
    } else {
      _savedIds.add(id);
    }
    await _persistSaved();
    notifyListeners();
  }

  // ---------- Resep & draf milik pengguna ----------

  List<Recipe> get myRecipes =>
      _userRecipes.where((r) => r.authorId == _ownerId && !r.isDraft).toList();

  List<Recipe> get myDrafts => List.unmodifiable(_drafts);

  /// Simpan draf (baru atau pembaruan). Mengembalikan resep yang tersimpan.
  Future<Recipe> saveDraft(Recipe recipe) async {
    final draft = recipe.copyWith(
      isDraft: true,
      isCreatedByUser: true,
      authorId: recipe.authorId.isEmpty ? _ownerId : recipe.authorId,
    );
    final index = _drafts.indexWhere((r) => r.id == draft.id);
    if (index == -1) {
      _drafts.add(draft);
    } else {
      _drafts[index] = draft;
    }
    await _persistRecipes(_draftKey, _drafts);
    notifyListeners();
    return draft;
  }

  Future<void> deleteDraft(String id) async {
    _drafts.removeWhere((r) => r.id == id);
    await _persistRecipes(_draftKey, _drafts);
    notifyListeners();
  }

  /// Terbitkan resep: draf aslinya dihapus dari daftar draf.
  Future<Recipe> publish(Recipe recipe) async {
    final published = recipe.copyWith(
      isDraft: false,
      isCreatedByUser: true,
      authorId: recipe.authorId.isEmpty ? _ownerId : recipe.authorId,
    );
    _drafts.removeWhere((r) => r.id == published.id);
    final index = _userRecipes.indexWhere((r) => r.id == published.id);
    if (index == -1) {
      _userRecipes.add(published);
    } else {
      _userRecipes[index] = published;
    }
    await _persistRecipes(_draftKey, _drafts);
    await _persistRecipes(_userRecipeKey, _userRecipes);
    notifyListeners();
    return published;
  }

  Future<void> deleteRecipe(String id) async {
    _userRecipes.removeWhere((r) => r.id == id);
    _drafts.removeWhere((r) => r.id == id);
    _savedIds.remove(id);
    await _persistRecipes(_userRecipeKey, _userRecipes);
    await _persistRecipes(_draftKey, _drafts);
    await _persistSaved();
    notifyListeners();
  }

  // ---------- Bantuan foto & bahan ----------

  /// Salin foto pilihan pengguna ke penyimpanan aplikasi.
  Future<String?> persistImage(String sourcePath, String key) =>
      _db.copyImageToAppDir(
        sourcePath,
        '${_ownerId}_$key'.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_'),
      );

  /// Bahan langkah: cocokkan nama bahan resep terhadap langkah, lalu
  /// skalakan sesuai porsi target. Dipakai mode memasak untuk chip bahan.
  static List<RecipeIngredient> ingredientsForStep(
    Recipe recipe,
    CookingStep step, {
    required int targetServings,
  }) {
    final names = step.ingredientNames.isNotEmpty
        ? step.ingredientNames
        : _detectIngredientNames(recipe, step);
    final result = <RecipeIngredient>[];
    for (final name in names) {
      final match = recipe.ingredients.firstWhere(
        (i) => i.name.toLowerCase() == name.toLowerCase(),
        orElse: () => recipe.ingredients.firstWhere(
          (i) => i.name.toLowerCase().contains(name.toLowerCase()),
          orElse: () => RecipeIngredient(name: name, qty: 0, scalable: false),
        ),
      );
      result.add(PortionCalculator.scale(
        match,
        baseServings: recipe.baseServings,
        targetServings: targetServings,
      ));
    }
    return result;
  }

  /// Deteksi sederhana: nama bahan disebut dalam teks instruksi.
  static List<String> _detectIngredientNames(Recipe recipe, CookingStep step) {
    final text = step.instruction.toLowerCase();
    return recipe.ingredients
        .where((i) {
          final base = i.name.split(',').first.toLowerCase().trim();
          return base.length > 3 && text.contains(base);
        })
        .map((i) => i.name)
        .toList();
  }
}