/// Satu bahan dalam resep.
/// [qty] == 0 berarti tak terukur ("secukupnya") dan [scalable] == false
/// agar jumlahnya tidak ikut berubah saat porsi diatur.
class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    this.qty = 0,
    this.unit = '',
    this.scalable = true,
  });

  final String name;
  final double qty;
  final String unit;
  final bool scalable;

  RecipeIngredient copyWith({String? name, double? qty, String? unit, bool? scalable}) {
    return RecipeIngredient(
      name: name ?? this.name,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
      scalable: scalable ?? this.scalable,
    );
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: (json['name'] as String?) ?? '',
      qty: (json['qty'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] as String?) ?? '',
      scalable: (json['scalable'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'qty': qty,
        'unit': unit,
        'scalable': scalable,
      };
}
