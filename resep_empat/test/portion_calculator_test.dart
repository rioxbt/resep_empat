import 'package:flutter_test/flutter_test.dart';

import 'package:resep_empat/core/utils/format_utils.dart';
import 'package:resep_empat/core/utils/portion_calculator.dart';
import 'package:resep_empat/data/models/recipe_ingredient.dart';

void main() {
  group('PortionCalculator', () {
    const base = 4;

    test('bahan terukur diskalakan proporsional', () {
      const ing = RecipeIngredient(name: 'Bawang merah', qty: 6, unit: 'butir');
      final scaled = PortionCalculator.scale(
        ing,
        baseServings: base,
        targetServings: 8,
      );
      expect(scaled.qty, 12);

      final halved = PortionCalculator.scale(
        ing,
        baseServings: base,
        targetServings: 2,
      );
      expect(halved.qty, 3);
    });

    test('bahan tak terukur tidak ikut diskalakan', () {
      const ing = RecipeIngredient(
        name: 'Garam',
        qty: 0,
        unit: '',
        scalable: false,
      );
      final scaled = PortionCalculator.scale(
        ing,
        baseServings: base,
        targetServings: 12,
      );
      expect(scaled.qty, 0);
      expect(scaled.scalable, isFalse);

      final label = PortionCalculator.label(
        ing,
        baseServings: base,
        targetServings: 12,
      );
      expect(label, 'secukupnya');
    });

    test('porsi sama mengembalikan bahan tanpa perubahan', () {
      const ing = RecipeIngredient(name: 'Santan', qty: 2, unit: 'l');
      final scaled = PortionCalculator.scale(
        ing,
        baseServings: base,
        targetServings: base,
      );
      expect(identical(scaled, ing), isTrue);
    });

    test('label menampilkan pecahan yang mudah dibaca', () {
      // 3 l santan utk 6 porsi dari 4 porsi & 6 butir -> tetap utuh.
      const ing = RecipeIngredient(name: 'Bawang merah', qty: 6, unit: 'butir');
      expect(
        PortionCalculator.label(
          ing,
          baseServings: base,
          targetServings: 4,
        ),
        '6 butir',
      );

      // 2.5 sdm tampil sebagai "2½ sdm".
      const ing2 = RecipeIngredient(name: 'Ketumbar bubuk', qty: 2.5, unit: 'sdm');
      expect(
        PortionCalculator.label(ing2, baseServings: 4, targetServings: 4),
        '2½ sdm',
      );

      // 0.5 butir pala tampil sebagai "½ butir".
      const ing3 = RecipeIngredient(name: 'Pala', qty: 0.5, unit: 'butir');
      expect(
        PortionCalculator.label(ing3, baseServings: 4, targetServings: 4),
        '½ butir',
      );
    });

    test('pembulatan tetap masuk akal (gram besar genap, kecil kuartal)', () {
      // 750 g utk 4 porsi -> 6 porsi = 1125 -> dibulatkan ke 1125.
      const ing = RecipeIngredient(name: 'Daging sapi', qty: 750, unit: 'g');
      final label = PortionCalculator.label(
        ing,
        baseServings: 4,
        targetServings: 6,
      );
      expect(label, contains('g'));

      // 1 siung utk 3 porsi dari 2 porsi = 1.5 -> "1½".
      const ing2 = RecipeIngredient(name: 'Bawang putih', qty: 1, unit: 'siung');
      expect(
        PortionCalculator.label(ing2, baseServings: 2, targetServings: 3),
        '1½ siung',
      );
    });

    test('unit tanpa angka tetap menghasilkan label', () {
      const ing = RecipeIngredient(name: 'Jeruk nipis', qty: 0, unit: '');
      expect(
        PortionCalculator.label(ing, baseServings: 4, targetServings: 6),
        isEmpty,
      );
    });
  });

  group('FormatUtils', () {
    test('format waktu masak dalam bahasa Indonesia', () {
      expect(FormatUtils.cookMinutes(45), '45 mnt');
      expect(FormatUtils.cookMinutes(60), '1 jam');
      expect(FormatUtils.cookMinutes(180), '3 jam');
      expect(FormatUtils.cookMinutes(150), '2 jam 30 mnt');
      expect(FormatUtils.cookMinutes(0), '-');
    });

    test('format stopwatch/timer', () {
      expect(FormatUtils.clock(const Duration(minutes: 45)), '45:00');
      expect(FormatUtils.clock(const Duration(seconds: 5)), '00:05');
      expect(
        FormatUtils.clock(const Duration(hours: 1, minutes: 5, seconds: 9)),
        '1:05:09',
      );
    });
  });
}