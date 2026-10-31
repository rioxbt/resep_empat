import '../../data/models/cooking_step.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_ingredient.dart';
import '../../data/models/recipe_region.dart';

import 'province_recipes.dart';

/// Data resep awal bawaan aplikasi (lokal, tanpa backend).
/// Meliputi satu resep khas untuk seluruh 38 provinsi Indonesia.
/// Foto dari Wikimedia/Wikipedia yang sesuai nama masakan; kegagalan
/// memuat ditangani dengan fallback visual yang menarik.
final List<Recipe> seedRecipes = [..._part1, ...provinceRecipes];

final List<Recipe> _part1 = [
  const Recipe(
    id: 'seed-rendang',
    title: 'Rendang Minang',
    origin: 'Sumatera Barat',
    region: RecipeRegion.sumatera,
    authorName: 'Bu Ratna',
    imageUrl: '',
    prepMinutes: 40,
    cookMinutes: 180,
    baseServings: 6,
    difficulty: RecipeDifficulty.sedang,
    note: 'Rendang diaduk terus setelah santan masuk agar tidak gosong.',
    rating: 4.9,
    reviewCount: 214,
    ingredients: [
      RecipeIngredient(name: 'Daging sapi, potong 8', qty: 1, unit: 'kg'),
      RecipeIngredient(name: 'Santan kental', qty: 2, unit: 'l'),
      RecipeIngredient(name: 'Bawang merah', qty: 10, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 6, unit: 'siung'),
      RecipeIngredient(name: 'Cabai merah kering, rendam', qty: 50, unit: 'g'),
      RecipeIngredient(name: 'Jahe', qty: 4, unit: 'cm'),
      RecipeIngredient(name: 'Kunyit', qty: 4, unit: 'cm'),
      RecipeIngredient(name: 'Serai, memarkan', qty: 3, unit: 'batang'),
      RecipeIngredient(name: 'Daun jeruk', qty: 10, unit: 'lembar'),
      RecipeIngredient(name: 'Kelapa sangrai, tumbuk kasar', qty: 100, unit: 'g'),
      RecipeIngredient(name: 'Garam dan gula merah', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Haluskan bawang merah, bawang putih, cabai, jahe, dan kunyit '
            'sampai benar-benar halus.',
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus bersama serai dan daun jeruk sampai wangi.',
        timerMinutes: 10,
        timerLabel: 'menumis bumbu',
        ingredientNames: ['Serai', 'Daun jeruk'],
      ),
      CookingStep(
        instruction:
            'Masukkan daging, aduk sampai berubah warna dan terbalut bumbu.',
      ),
      CookingStep(
        instruction:
            'Tuang santan, masak di api sedang sambil sesekali diaduk '
            'agar santan tidak pecah.',
        timerMinutes: 60,
        timerLabel: 'memasak rendang',
        ingredientNames: ['Santan'],
      ),
      CookingStep(
        instruction:
            'Kecilkan api, tambahkan kelapa sangrai, masak sampai kuah '
            'kering dan bewarna cokelat mengilap.',
        timerMinutes: 75,
        timerLabel: 'mengentalkan rendang',
        ingredientNames: ['Kelapa sangrai', 'Santan'],
      ),
      CookingStep(
        instruction:
            'Koreksi rasa dengan garam dan gula merah, sajikan bersama '
            'nasi hangat.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-pempek',
    title: 'Pempek Kapal Selam',
    origin: 'Sumatera Selatan',
    region: RecipeRegion.sumatera,
    authorName: 'Dewi',
    imageUrl: '',
    prepMinutes: 45,
    cookMinutes: 60,
    baseServings: 4,
    difficulty: RecipeDifficulty.sedang,
    note: 'Cuko lebih mantap bila dibuat sehari sebelumnya.',
    rating: 4.8,
    reviewCount: 176,
    ingredients: [
      RecipeIngredient(name: 'Ikan tenggiri giling', qty: 500, unit: 'g'),
      RecipeIngredient(name: 'Tepung sagu', qty: 250, unit: 'g'),
      RecipeIngredient(name: 'Air es', qty: 300, unit: 'ml'),
      RecipeIngredient(name: 'Telur (isi kapal selam)', qty: 4, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih, haluskan', qty: 4, unit: 'siung'),
      RecipeIngredient(name: 'Gula merah (cuko)', qty: 200, unit: 'g'),
      RecipeIngredient(name: 'Asam jawa (cuko)', qty: 50, unit: 'g'),
      RecipeIngredient(name: 'Cabai rawit (cuko)', qty: 10, unit: 'buah'),
      RecipeIngredient(name: 'Air untuk cuko', qty: 500, unit: 'ml'),
      RecipeIngredient(name: 'Garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Buat cuko: rebus gula merah, asam jawa, cabai, dan air sampai '
            'larut, saring lalu dinginkan.',
        timerMinutes: 15,
        timerLabel: 'merebus cuko',
        ingredientNames: ['Gula merah', 'Asam jawa', 'Cabai rawit'],
      ),
      CookingStep(
        instruction:
            'Campur ikan giling, bawang putih, dan garam sampai kental '
            'dan lengket.',
        ingredientNames: ['Ikan tenggiri giling', 'Bawang putih'],
      ),
      CookingStep(
        instruction:
            'Masukkan tepung sagu sedikit demi sedikit sambil menuang air es, '
            'uleni sampai bisa dibentuk.',
        ingredientNames: ['Tepung sagu', 'Air es'],
      ),
      CookingStep(
        instruction:
            'Bentuk adonan menjadi cawan, isi dengan telur utuh, lalu tutup '
            'membentuk kapal selam.',
        ingredientNames: ['Telur'],
      ),
      CookingStep(
        instruction:
            'Rebus pempek dalam air mendidih sampai mengapung, angkat, tiriskan.',
        timerMinutes: 10,
        timerLabel: 'merebus pempek',
      ),
      CookingStep(
        instruction:
            'Goreng sebentar sampai permukaan kering, sajikan dengan cuko.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-gudeg',
    title: 'Gudeg Jogja',
    origin: 'DI Yogyakarta',
    region: RecipeRegion.jawa,
    authorName: 'Pak Budi',
    imageUrl: '',
    prepMinutes: 30,
    cookMinutes: 240,
    baseServings: 6,
    difficulty: RecipeDifficulty.sedang,
    note: 'Daun jati memberi warna merah cokelat khas gudeg.',
    rating: 4.7,
    reviewCount: 143,
    ingredients: [
      RecipeIngredient(name: 'Nangka muda, potong', qty: 1, unit: 'kg'),
      RecipeIngredient(name: 'Santan kental', qty: 2, unit: 'l'),
      RecipeIngredient(name: 'Bawang merah', qty: 10, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 8, unit: 'siung'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 5, unit: 'butir'),
      RecipeIngredient(name: 'Ketumbar bubuk', qty: 2, unit: 'sdm'),
      RecipeIngredient(name: 'Gula merah', qty: 150, unit: 'g'),
      RecipeIngredient(name: 'Daun jati kering', qty: 10, unit: 'lembar'),
      RecipeIngredient(name: 'Daun salam', qty: 6, unit: 'lembar'),
      RecipeIngredient(name: 'Telur rebus', qty: 6, unit: 'butir'),
      RecipeIngredient(name: 'Garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Rebus nangka muda bersama daun jati sampai lembut dan bewarna '
            'merah, tiriskan.',
        timerMinutes: 90,
        timerLabel: 'merebus nangka',
        ingredientNames: ['Nangka muda', 'Daun jati kering'],
      ),
      CookingStep(
        instruction: 'Haluskan bawang merah, bawang putih, kemiri, dan ketumbar.',
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus bersama daun salam sampai wangi, masukkan '
            'gula merah sampai larut.',
        timerMinutes: 10,
        timerLabel: 'menumis bumbu',
        ingredientNames: ['Gula merah', 'Daun salam'],
      ),
      CookingStep(
        instruction:
            'Masukkan nangka dan santan, masak di api kecil sampai kuah '
            'menyusut dan kering.',
        timerMinutes: 120,
        timerLabel: 'memasak gudeg',
        ingredientNames: ['Nangka muda', 'Santan'],
      ),
      CookingStep(
        instruction:
            'Rebus telur dalam santan tersisa sampai kecokelatan untuk '
            'kuah areh.',
        timerMinutes: 30,
        timerLabel: 'membuat areh',
        ingredientNames: ['Telur rebus', 'Santan'],
      ),
      CookingStep(
        instruction: 'Sajikan gudeg dengan nasi, areh, ayam kampung, dan krecek.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-coto',
    title: 'Coto Makassar',
    origin: 'Sulawesi Selatan',
    region: RecipeRegion.sulawesi,
    authorName: 'Sari',
    imageUrl: '',
    prepMinutes: 45,
    cookMinutes: 150,
    baseServings: 6,
    difficulty: RecipeDifficulty.sedang,
    note: 'Kacang tanah dihaluskan tanpa kulit agar kuah bening dan pekat.',
    rating: 4.8,
    reviewCount: 198,
    ingredients: [
      RecipeIngredient(name: 'Daging sapi', qty: 750, unit: 'g'),
      RecipeIngredient(name: 'Jeroan (hati/limpa), rebus', qty: 300, unit: 'g'),
      RecipeIngredient(name: 'Kacang tanah, sangrai', qty: 200, unit: 'g'),
      RecipeIngredient(name: 'Bawang putih', qty: 8, unit: 'siung'),
      RecipeIngredient(name: 'Bawang merah', qty: 10, unit: 'butir'),
      RecipeIngredient(name: 'Ketumbar bubuk', qty: 2, unit: 'sdm'),
      RecipeIngredient(name: 'Jintan bubuk', qty: 1, unit: 'sdt'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 6, unit: 'butir'),
      RecipeIngredient(name: 'Serai, memarkan', qty: 2, unit: 'batang'),
      RecipeIngredient(name: 'Daun salam', qty: 4, unit: 'lembar'),
      RecipeIngredient(name: 'Burasa atau ketupat', qty: 6, unit: 'buah'),
      RecipeIngredient(name: 'Garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Rebus daging dan jeroan sampai empuk, sisihkan kaldunya.',
        timerMinutes: 90,
        timerLabel: 'merebus daging',
        ingredientNames: ['Daging sapi'],
      ),
      CookingStep(
        instruction: 'Haluskan kacang tanah sangrai tanpa kulit.',
        ingredientNames: ['Kacang tanah'],
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus bersama serai dan daun salam sampai matang.',
        timerMinutes: 10,
        timerLabel: 'menumis bumbu',
        ingredientNames: ['Serai', 'Daun salam', 'Bawang merah', 'Bawang putih'],
      ),
      CookingStep(
        instruction:
            'Masukkan tumisan bumbu ke kaldu, rebus kembali sampai harum.',
        timerMinutes: 15,
        timerLabel: 'merebus kuah',
      ),
      CookingStep(
        instruction:
            'Larutkan bubur kacang ke kuah sedikit demi sedikit, aduk sampai '
            'kuah pekat dan kental.',
        timerMinutes: 30,
        timerLabel: 'mengentalkan kuah',
        ingredientNames: ['Kacang tanah'],
      ),
      CookingStep(
        instruction:
            'Sajikan coto dengan burasa, sambal, dan perasan jeruk nipis.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-soto-ayam',
    title: 'Soto Ayam Lamongan',
    origin: 'Jawa Timur',
    region: RecipeRegion.jawa,
    authorName: 'Bu Ratna',
    imageUrl: '',
    prepMinutes: 15,
    cookMinutes: 45,
    baseServings: 4,
    difficulty: RecipeDifficulty.mudah,
    note: 'Ayam direbus 45 menit lebih dulu sampai benar-benar empuk.',
    rating: 4.9,
    reviewCount: 128,
    ingredients: [
      RecipeIngredient(name: 'Ayam kampung, potong 4', qty: 1, unit: 'ekor'),
      RecipeIngredient(name: 'Serai, memarkan', qty: 2, unit: 'batang'),
      RecipeIngredient(name: 'Kunyit, bakar', qty: 3, unit: 'cm'),
      RecipeIngredient(name: 'Bawang putih', qty: 5, unit: 'siung'),
      RecipeIngredient(name: 'Bawang merah', qty: 6, unit: 'butir'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 3, unit: 'butir'),
      RecipeIngredient(name: 'Jahe', qty: 2, unit: 'cm'),
      RecipeIngredient(name: 'Telur rebus', qty: 4, unit: 'butir'),
      RecipeIngredient(name: 'Kol, iris halus', qty: 200, unit: 'g'),
      RecipeIngredient(name: 'Bihun, seduh', qty: 100, unit: 'g'),
      RecipeIngredient(name: 'Jeruk nipis dan sambal', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Haluskan bawang merah, bawang putih, kunyit, kemiri, dan jahe.',
      ),
      CookingStep(
        instruction:
            'Rebus ayam bersama serai dan kunyit sampai empuk, sisihkan '
            'kaldunya.',
        timerMinutes: 45,
        timerLabel: 'rebus ayam',
        ingredientNames: ['Ayam kampung', 'Serai', 'Kunyit'],
      ),
      CookingStep(
        instruction: 'Goreng ayam sebentar lalu suwir-suwir dagingnya.',
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus, masukkan ke kaldu, rebus dan koreksi rasa.',
        timerMinutes: 15,
        timerLabel: 'merebus kuah',
      ),
      CookingStep(
        instruction:
            'Taruh kol, bihun, telur, dan suwiran ayam di dalam mangkuk.',
        ingredientNames: ['Kol', 'Bihun', 'Telur rebus'],
      ),
      CookingStep(
        instruction:
            'Siram dengan kuah panas, taburi koya dan bawang goreng, '
            'sajikan dengan jeruk nipis.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-sate-lilit',
    title: 'Sate Lilit Bali',
    origin: 'Bali',
    region: RecipeRegion.baliNusra,
    authorName: 'Wayan',
    imageUrl: '',
    prepMinutes: 40,
    cookMinutes: 30,
    baseServings: 4,
    difficulty: RecipeDifficulty.sedang,
    note: 'Lilit pada batang serai agar aromanya ikut terbakar manis.',
    rating: 4.7,
    reviewCount: 97,
    ingredients: [
      RecipeIngredient(name: 'Ikan tuna, cincang halus', qty: 500, unit: 'g'),
      RecipeIngredient(name: 'Kelapa parut', qty: 100, unit: 'g'),
      RecipeIngredient(name: 'Bawang merah', qty: 8, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 4, unit: 'siung'),
      RecipeIngredient(name: 'Cabai rawit', qty: 15, unit: 'buah'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 5, unit: 'butir'),
      RecipeIngredient(name: 'Kunyit', qty: 3, unit: 'cm'),
      RecipeIngredient(name: 'Serai (bumbu + tusuk)', qty: 10, unit: 'batang'),
      RecipeIngredient(name: 'Daun jeruk, iris halus', qty: 6, unit: 'lembar'),
      RecipeIngredient(name: 'Minyak untuk membakar', qty: 2, unit: 'sdm'),
      RecipeIngredient(name: 'Gula dan garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Haluskan bawang merah, bawang putih, cabai, kemiri, kunyit, '
            'dan serai (base genep).',
      ),
      CookingStep(
        instruction:
            'Campur ikan cincang, kelapa parut, daun jeruk, dan bumbu; '
            'uleni sampai dapat dibentuk.',
        ingredientNames: ['Ikan tuna', 'Kelapa parut', 'Daun jeruk'],
      ),
      CookingStep(
        instruction:
            'Lilit adonan di sekeliling batang serai membentuk silinder '
            'padat.',
        ingredientNames: ['Serai'],
      ),
      CookingStep(
        instruction:
            'Bakar di atas bara sedang sambil diolesi minyak, balik dua kali '
            'sampai kecokelatan.',
        timerMinutes: 20,
        timerLabel: 'membakar sate',
        ingredientNames: ['Minyak untuk membakar'],
      ),
      CookingStep(
        instruction: 'Sajikan sate lilit hangat bersama sambal matah.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-soto-banjar',
    title: 'Soto Banjar',
    origin: 'Kalimantan Selatan',
    region: RecipeRegion.kalimantan,
    authorName: 'Hj. Nurhayati',
    imageUrl: '',
    prepMinutes: 30,
    cookMinutes: 90,
    baseServings: 4,
    difficulty: RecipeDifficulty.sedang,
    note: 'Kayu manis dan cengkeh memasak bersama ayam agar kuah wangi.',
    rating: 4.6,
    reviewCount: 88,
    ingredients: [
      RecipeIngredient(name: 'Ayam, potong 4', qty: 1, unit: 'ekor'),
      RecipeIngredient(name: 'Bawang merah', qty: 8, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 4, unit: 'siung'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 3, unit: 'butir'),
      RecipeIngredient(name: 'Kunyit', qty: 2, unit: 'cm'),
      RecipeIngredient(name: 'Kayu manis', qty: 1, unit: 'batang'),
      RecipeIngredient(name: 'Cengkeh', qty: 3, unit: 'butir'),
      RecipeIngredient(name: 'Pala, parut', qty: 0.25, unit: 'butir'),
      RecipeIngredient(name: 'Serai, memarkan', qty: 2, unit: 'batang'),
      RecipeIngredient(name: 'Suun, seduh', qty: 100, unit: 'g'),
      RecipeIngredient(name: 'Telur rebus', qty: 4, unit: 'butir'),
      RecipeIngredient(name: 'Kentang goreng', qty: 2, unit: 'buah'),
      RecipeIngredient(name: 'Perasan jeruk nipis', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Rebus ayam bersama serai, kayu manis, dan cengkeh sampai matang; '
            'sisihkan kaldunya.',
        timerMinutes: 40,
        timerLabel: 'merebus ayam',
        ingredientNames: ['Ayam', 'Serai', 'Kayu manis', 'Cengkeh'],
      ),
      CookingStep(
        instruction:
            'Haluskan bawang merah, bawang putih, kemiri, kunyit, dan pala.',
        ingredientNames: ['Bawang merah', 'Bawang putih', 'Kemiri', 'Kunyit'],
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus tanpa minyak sampai kering dan wangi, '
            'masukkan ke kaldu.',
      ),
      CookingStep(
        instruction: 'Rebus kaldu bersama bumbu, koreksi rasa.',
        timerMinutes: 15,
        timerLabel: 'merebus kuah',
      ),
      CookingStep(
        instruction:
            'Goreng ayam sebentar lalu suwir-suwir; siapkan suun, telur, '
            'dan kentang goreng di mangkuk.',
        ingredientNames: ['Suun', 'Telur rebus', 'Kentang goreng'],
      ),
      CookingStep(
        instruction:
            'Siram dengan kuah panas, sajikan dengan perasan jeruk nipis '
            'dan sambal.',
      ),
    ],
  ),
  const Recipe(
    id: 'seed-ikan-kuah-kuning',
    title: 'Ikan Kuah Kuning',
    origin: 'Papua Barat Daya',
    region: RecipeRegion.malukuPapua,
    authorName: 'Upu Marini',
    imageUrl: '',
    prepMinutes: 15,
    cookMinutes: 40,
    baseServings: 4,
    difficulty: RecipeDifficulty.mudah,
    rating: 4.8,
    reviewCount: 74,
    ingredients: [
      RecipeIngredient(name: 'Ikan kakap, potong', qty: 1, unit: 'kg'),
      RecipeIngredient(name: 'Kunyit, bakar', qty: 5, unit: 'cm'),
      RecipeIngredient(name: 'Jahe', qty: 3, unit: 'cm'),
      RecipeIngredient(name: 'Bawang merah', qty: 8, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 4, unit: 'siung'),
      RecipeIngredient(name: 'Kemiri, sangrai', qty: 3, unit: 'butir'),
      RecipeIngredient(name: 'Cabai rawit', qty: 10, unit: 'buah'),
      RecipeIngredient(name: 'Tomat', qty: 2, unit: 'buah'),
      RecipeIngredient(name: 'Jeruk nipis', qty: 2, unit: 'buah'),
      RecipeIngredient(name: 'Daun kemangi', qty: 2, unit: 'ikat'),
      RecipeIngredient(name: 'Air', qty: 800, unit: 'ml'),
      RecipeIngredient(name: 'Garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Lumuri ikan dengan perasan jeruk nipis dan garam, diamkan '
            'sebentar agar amis hilang.',
        timerMinutes: 10,
        timerLabel: 'membumbui ikan',
        ingredientNames: ['Jeruk nipis'],
      ),
      CookingStep(
        instruction:
            'Tumis bumbu halus (kunyit, jahe, bawang, cabai, kemiri) '
            'bersama tomat sampai matang.',
        timerMinutes: 8,
        timerLabel: 'menumis bumbu',
        ingredientNames: ['Kunyit', 'Tomat', 'Cabai rawit'],
      ),
      CookingStep(
        instruction: 'Tuang air, rebus sampai mendidih dan harum.',
        timerMinutes: 15,
        timerLabel: 'merebus kuah',
        ingredientNames: ['Air'],
      ),
      CookingStep(
        instruction: 'Masukkan ikan, masak sampai matang tanpa diaduk berlebihan.',
        timerMinutes: 10,
        timerLabel: 'memasak ikan',
        ingredientNames: ['Ikan kakap'],
      ),
      CookingStep(
        instruction:
            'Tambahkan daun kemangi, matikan api, sajikan kuah kuning '
            'hangat dengan nasi.',
        ingredientNames: ['Daun kemangi'],
      ),
    ],
  ),
  const Recipe(
    id: 'seed-mie-aceh',
    title: 'Mie Aceh',
    origin: 'Aceh',
    region: RecipeRegion.sumatera,
    authorName: 'Rizal',
    imageUrl: '',
    prepMinutes: 20,
    cookMinutes: 25,
    baseServings: 2,
    difficulty: RecipeDifficulty.sedang,
    note: 'Bumbu harus matang total agar tidak berbau tajam.',
    rating: 4.7,
    reviewCount: 112,
    ingredients: [
      RecipeIngredient(name: 'Mie kuning kering', qty: 400, unit: 'g'),
      RecipeIngredient(name: 'Daging sapi, iris tipis', qty: 250, unit: 'g'),
      RecipeIngredient(name: 'Bawang merah', qty: 6, unit: 'butir'),
      RecipeIngredient(name: 'Bawang putih', qty: 4, unit: 'siung'),
      RecipeIngredient(name: 'Cabai merah keriting', qty: 10, unit: 'buah'),
      RecipeIngredient(name: 'Tomat', qty: 1, unit: 'buah'),
      RecipeIngredient(name: 'Kunyit', qty: 2, unit: 'cm'),
      RecipeIngredient(name: 'Bubuk kari', qty: 1, unit: 'sdm'),
      RecipeIngredient(name: 'Kol, iris', qty: 200, unit: 'g'),
      RecipeIngredient(name: 'Tauge', qty: 100, unit: 'g'),
      RecipeIngredient(name: 'Daun bawang dan seledri', qty: 2, unit: 'batang'),
      RecipeIngredient(name: 'Kecap manis dan garam', qty: 0, unit: '', scalable: false),
    ],
    steps: [
      CookingStep(
        instruction:
            'Haluskan bawang merah, bawang putih, cabai, tomat, dan kunyit.',
      ),
      CookingStep(
        instruction: 'Tumis bumbu halus dan bubuk kari sampai matang total.',
        timerMinutes: 8,
        timerLabel: 'menumis bumbu',
        ingredientNames: ['Bubuk kari'],
      ),
      CookingStep(
        instruction:
            'Masukkan daging, masak sampai berubah warna dan bumbu meresap.',
        ingredientNames: ['Daging sapi'],
      ),
      CookingStep(
        instruction: 'Tuang sedikit air, masak sampai daging empuk.',
        timerMinutes: 15,
        timerLabel: 'memasak daging',
      ),
      CookingStep(
        instruction:
            'Masukkan mie, kol, dan tauge; tumis sampai semua tercampur rata.',
        ingredientNames: ['Mie kuning kering', 'Kol', 'Tauge'],
      ),
      CookingStep(
        instruction:
            'Tambahkan kecap manis, koreksi rasa, hidangkan dengan taburan '
            'daun bawang dan seledri.',
        ingredientNames: ['Kecap manis', 'Daun bawang dan seledri'],
      ),
    ],
  ),
];
