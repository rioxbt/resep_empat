import 'cooking_step.dart';
import 'recipe_ingredient.dart';
import 'recipe_region.dart';

/// Tingkat kesulitan resep.
enum RecipeDifficulty { mudah, sedang, sulit }

extension RecipeDifficultyX on RecipeDifficulty {
  String get label {
    switch (this) {
      case RecipeDifficulty.mudah:
        return 'Mudah';
      case RecipeDifficulty.sedang:
        return 'Sedang';
      case RecipeDifficulty.sulit:
        return 'Sulit';
    }
  }

  static RecipeDifficulty fromName(String name) {
    for (final d in RecipeDifficulty.values) {
      if (d.name == name.toLowerCase()) return d;
    }
    return RecipeDifficulty.sedang;
  }
}

/// Entitas utama aplikasi: sebuah resep masakan.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.origin,
    required this.region,
    required this.authorName,
    this.authorId = '',
    this.imageUrl = '',
    this.prepMinutes = 15,
    this.cookMinutes = 45,
    this.baseServings = 4,
    this.difficulty = RecipeDifficulty.sedang,
    this.note,
    this.ingredients = const [],
    this.steps = const [],
    this.rating,
    this.reviewCount,
    this.isOwnRecipe = true,
    this.isDraft = false,
    this.isCreatedByUser = false,
    this.createdAt,
  });

  final String id;
  final String title;

  /// Asal spesifik, mis. "Sumatera Barat" atau "Jawa Timur".
  final String origin;
  final RecipeRegion region;

  final String authorName;
  final String authorId;

  /// URL http(s) atau path file lokal (hasil unggahan pengguna).
  final String imageUrl;
  final int prepMinutes;
  final int cookMinutes;
  final int baseServings;
  final RecipeDifficulty difficulty;

  /// Catatan penting sebelum memasak (label "Perhatian" pada desain).
  final String? note;
  final List<RecipeIngredient> ingredients;
  final List<CookingStep> steps;

  final double? rating;
  final int? reviewCount;

  /// Asal resep: true = "Resep sendiri", false = "Dari orang lain".
  final bool isOwnRecipe;
  final bool isDraft;

  /// true jika resep dibuat pengguna (bukan data awal bawaan).
  final bool isCreatedByUser;
  final DateTime? createdAt;

  int get totalMinutes => prepMinutes + cookMinutes;

  Recipe copyWith({
    String? id,
    String? title,
    String? origin,
    RecipeRegion? region,
    String? authorName,
    String? authorId,
    String? imageUrl,
    int? prepMinutes,
    int? cookMinutes,
    int? baseServings,
    RecipeDifficulty? difficulty,
    String? note,
    List<RecipeIngredient>? ingredients,
    List<CookingStep>? steps,
    double? rating,
    int? reviewCount,
    bool? isOwnRecipe,
    bool? isDraft,
    bool? isCreatedByUser,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      origin: origin ?? this.origin,
      region: region ?? this.region,
      authorName: authorName ?? this.authorName,
      authorId: authorId ?? this.authorId,
      imageUrl: imageUrl ?? this.imageUrl,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      cookMinutes: cookMinutes ?? this.cookMinutes,
      baseServings: baseServings ?? this.baseServings,
      difficulty: difficulty ?? this.difficulty,
      note: note ?? this.note,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOwnRecipe: isOwnRecipe ?? this.isOwnRecipe,
      isDraft: isDraft ?? this.isDraft,
      isCreatedByUser: isCreatedByUser ?? this.isCreatedByUser,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      origin: (json['origin'] as String?) ?? '',
      region: RecipeRegion.fromName((json['region'] as String?) ?? 'jawa'),
      authorName: (json['authorName'] as String?) ?? '',
      authorId: (json['authorId'] as String?) ?? '',
      imageUrl: (json['imageUrl'] as String?) ?? '',
      prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 15,
      cookMinutes: (json['cookMinutes'] as num?)?.toInt() ?? 45,
      baseServings: (json['baseServings'] as num?)?.toInt() ?? 4,
      difficulty: RecipeDifficultyX.fromName(
        (json['difficulty'] as String?) ?? 'sedang',
      ),
      note: json['note'] as String?,
      ingredients: ((json['ingredients'] as List?) ?? const [])
          .map((e) => RecipeIngredient.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      steps: ((json['steps'] as List?) ?? const [])
          .map((e) => CookingStep.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: (json['reviewCount'] as num?)?.toInt(),
      isOwnRecipe: (json['isOwnRecipe'] as bool?) ?? true,
      isDraft: (json['isDraft'] as bool?) ?? false,
      isCreatedByUser: (json['isCreatedByUser'] as bool?) ?? false,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'origin': origin,
        'region': region.name,
        'authorName': authorName,
        'authorId': authorId,
        'imageUrl': imageUrl,
        'prepMinutes': prepMinutes,
        'cookMinutes': cookMinutes,
        'baseServings': baseServings,
        'difficulty': difficulty.name,
        'note': note,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps.map((e) => e.toJson()).toList(),
        'rating': rating,
        'reviewCount': reviewCount,
        'isOwnRecipe': isOwnRecipe,
        'isDraft': isDraft,
        'isCreatedByUser': isCreatedByUser,
        'createdAt': createdAt?.toIso8601String(),
      };
}
