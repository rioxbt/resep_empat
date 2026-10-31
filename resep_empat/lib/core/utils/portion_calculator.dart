import '../../data/models/recipe_ingredient.dart';

/// Perhitungan kebutuhan bahan berdasarkan jumlah porsi.
///
/// Aturan pembulatan agar hasil tetap masuk akal di dapur:
/// - Satuan tak terukur ("secukupnya", "sesuai selera") tidak diskalakan.
/// - Nilai >= 20 dibulatkan ke bilangan bulat (g/ml/menit besar).
/// - Nilai >= 10 dibulatkan ke 0,5.
/// - Nilai < 10 dibulatkan ke 1/4 (menampilkan pecahan ½, ¼, ¾).
class PortionCalculator {
  PortionCalculator._();

  /// Kembalikan bahan yang sudah diskalakan dari [baseServings]
  /// ke [targetServings].
  static RecipeIngredient scale(
    RecipeIngredient ingredient, {
    required int baseServings,
    required int targetServings,
  }) {
    if (!ingredient.scalable ||
        baseServings <= 0 ||
        targetServings <= 0 ||
        targetServings == baseServings) {
      return ingredient;
    }
    final factor = targetServings / baseServings;
    return ingredient.copyWith(qty: ingredient.qty * factor);
  }

  /// Label lengkap siap ditampilkan, mis. "5 siung", "1½ sdm", "secukupnya".
  static String label(
    RecipeIngredient ingredient, {
    required int baseServings,
    required int targetServings,
  }) {
    if (!ingredient.scalable) return 'secukupnya';
    final scaled = scale(
      ingredient,
      baseServings: baseServings,
      targetServings: targetServings,
    );
    final qtyText = quantityText(scaled.qty);
    if (qtyText.isEmpty) return scaled.unit;
    if (scaled.unit.isEmpty) return qtyText;
    return '$qtyText ${scaled.unit}';
  }

  /// Teks jumlah: 2.5 -> "2½", 0.5 -> "½", 450 -> "450".
  static String quantityText(double value) {
    if (value <= 0) return '';
    final rounded = _rounded(value);
    final whole = rounded.floor();
    final frac = rounded - whole;
    final fractions = {0.25: '¼', 0.5: '½', 0.75: '¾'};
    if (frac == 0) return '$whole';
    final fracText = fractions[double.parse(frac.toStringAsFixed(2))];
    if (whole == 0) return fracText ?? frac.toStringAsFixed(2);
    return '$whole${fracText ?? ''}';
  }

  static double _rounded(double value) {
    if (value >= 20) return value.roundToDouble();
    if (value >= 10) return (value * 2).roundToDouble() / 2;
    return (value * 4).roundToDouble() / 4;
  }
}
