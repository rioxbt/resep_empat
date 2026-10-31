/// Wilayah besar Indonesia untuk kategori Jelajah Nusantara.
enum RecipeRegion {
  sumatera('Sumatera', 'Rendang, Pempek, Mie Aceh'),
  jawa('Jawa', 'Gudeg, Rawon, Soto Lamongan'),
  baliNusra('Bali & Nusa Tenggara', 'Ayam Betutu, Sate Lilit, Ayam Taliwang'),
  kalimantan('Kalimantan', 'Soto Banjar, Juhu Singkah'),
  sulawesi('Sulawesi', 'Coto Makassar, Pallubasa, Tinutuan'),
  malukuPapua('Maluku & Papua', 'Papeda, Ikan Kuah Kuning');

  const RecipeRegion(this.label, this.exampleDishes);

  final String label;
  final String exampleDishes;

  static RecipeRegion fromName(String name) {
    return RecipeRegion.values.firstWhere(
      (r) => r.name == name,
      orElse: () => RecipeRegion.jawa,
    );
  }
}

/// Deskripsi singkat wilayah untuk halaman Jelajah Nusantara.
const Map<RecipeRegion, String> regionDescriptions = {
  RecipeRegion.sumatera:
      'Jagonya kuah kaya rempah dan santan, dari gulai hingga sambal pedas.',
  RecipeRegion.jawa:
      'Masakan manis-gurih yang lembut, kaya olahan kelapa dan bumbu tumis.',
  RecipeRegion.baliNusra:
      'Bumbu base genep, ikan segar, dan sate cincang khas pulau dewata.',
  RecipeRegion.kalimantan:
      'Kuah bening harum rempah dan olahan sagu khas Kalimantan.',
  RecipeRegion.sulawesi:
      'Sup daging dan kacang gurih penuh rempah dari timur Indonesia.',
  RecipeRegion.malukuPapua:
      'Ikan segar, kunyit, dan sagu — laut dan hutan di satu meja makan.',
};

/// 38 provinsi Indonesia (sah sejak 2022), dikelompokkan ke wilayah besar.
/// Dipakai untuk chip provinsi di Jelajah Nusantara agar daftarnya lengkap.
const Map<RecipeRegion, List<String>> provincesByRegion = {
  RecipeRegion.sumatera: [
    'Aceh',
    'Sumatera Utara',
    'Sumatera Barat',
    'Riau',
    'Kepulauan Riau',
    'Jambi',
    'Sumatera Selatan',
    'Kepulauan Bangka Belitung',
    'Bengkulu',
    'Lampung',
  ],
  RecipeRegion.jawa: [
    'DKI Jakarta',
    'Banten',
    'Jawa Barat',
    'Jawa Tengah',
    'DI Yogyakarta',
    'Jawa Timur',
  ],
  RecipeRegion.kalimantan: [
    'Kalimantan Barat',
    'Kalimantan Tengah',
    'Kalimantan Selatan',
    'Kalimantan Timur',
    'Kalimantan Utara',
  ],
  RecipeRegion.sulawesi: [
    'Sulawesi Utara',
    'Gorontalo',
    'Sulawesi Tengah',
    'Sulawesi Barat',
    'Sulawesi Selatan',
    'Sulawesi Tenggara',
  ],
  RecipeRegion.baliNusra: [
    'Bali',
    'Nusa Tenggara Barat',
    'Nusa Tenggara Timur',
  ],
  RecipeRegion.malukuPapua: [
    'Maluku',
    'Maluku Utara',
    'Papua',
    'Papua Barat',
    'Papua Barat Daya',
    'Papua Selatan',
    'Papua Tengah',
    'Papua Pegunungan',
  ],
};

