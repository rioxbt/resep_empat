/// Satu langkah memasak.
/// [timerMinutes] != null berarti langkah punya timer memasak.
/// [ingredientNames] berisi nama bahan yang dipakai langkah ini;
/// jika kosong, mode memasak akan mendeteksi otomatis dari teks instruksi.
class CookingStep {
  const CookingStep({
    required this.instruction,
    this.timerMinutes,
    this.timerLabel,
    this.ingredientNames = const [],
  });

  final String instruction;
  final int? timerMinutes;
  final String? timerLabel;
  final List<String> ingredientNames;

  bool get hasTimer => timerMinutes != null && timerMinutes! > 0;

  CookingStep copyWith({
    String? instruction,
    int? timerMinutes,
    String? timerLabel,
    List<String>? ingredientNames,
  }) {
    return CookingStep(
      instruction: instruction ?? this.instruction,
      timerMinutes: timerMinutes ?? this.timerMinutes,
      timerLabel: timerLabel ?? this.timerLabel,
      ingredientNames: ingredientNames ?? this.ingredientNames,
    );
  }

  factory CookingStep.fromJson(Map<String, dynamic> json) {
    return CookingStep(
      instruction: (json['instruction'] as String?) ?? '',
      timerMinutes: (json['timerMinutes'] as num?)?.toInt(),
      timerLabel: json['timerLabel'] as String?,
      ingredientNames:
          ((json['ingredientNames'] as List?) ?? const [])
              .map((e) => e.toString())
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'instruction': instruction,
        'timerMinutes': timerMinutes,
        'timerLabel': timerLabel,
        'ingredientNames': ingredientNames,
      };
}
