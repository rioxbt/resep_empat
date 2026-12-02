# ResepEmpat 🍲

**ResepEmpat — aplikasi sosial resep masakan Indonesia.** Jelajahi resep khas dari **seluruh 38 provinsi Indonesia**, tulis resep keluargamu sendiri, simpan favorit, dan masak dengan mode memasak yang punya timer.

> Seluruh antarmuka berbahasa Indonesia. Akun, resep, draf, dan daftar tersimpan disimpan **lokal di perangkat**. Bila `lib/firebase_options.dart` terisi, aplikasi berjalan dalam **mode daring** (masuk dengan Google, lupa sandi lewat email); bila tidak (atau inisialisasi gagal), aplikasi otomatis jatuh ke **mode lokal** dengan akun lokal. Berlaku di **Android** dan **Web (Chrome)**.

---

## ✨ Fitur

| Fitur | Ringkasan |
|---|---|
| **Beranda** | Feed resep awal dan akses cepat ke resep unggulan. |
| **Jelajah Nusantara** | 6 kartu wilayah yang bisa diperluas; chip per provinsi menampilkan jumlah resep lalu membuka daftar resep provinsi tersebut (dengan empty-state kontekstual bila kosong). |
| **+ Tulis** | Form tulis resep penuh: foto dari galeri/kamera, bahan ber-kuantitas, langkah ber-timer, tingkat kesulitan, porsi dasar. |
| **Tersimpan** | Bookmark resep untuk dimasak nanti. |
| **Profil** | Akun lokal (kata sandi di-hash, bukan teks biasa), ganti foto profil, tentang aplikasi. |
| **Mode memasak** | Instruksi langkah demi langkah, timer per langkah, layar tetap menyala (`wakelock_plus`). |
| **Kalkulator porsi** | Bahan ber-kuantitas diskalakan otomatis mengikuti porsi; bahan "secukupnya" tidak ikut diskalakan. |
| **Mode tamu** | Menjelajah tanpa akun; menulis resep akan diminta masuk/daftar dulu. |

## 🗺️ Cakupan 38 provinsi

Setiap provinsi punya **satu resep khas** — dari Rendang (Sumatera Barat), Pempek (Sumatera Selatan), Gudeg (DI Yogyakarta), Soto Betawi (DKI Jakarta), Ayam Taliwang (NTB), Soto Banjar (Kalimantan Selatan), Coto Makassar (Sulawesi Selatan), Gohu Ikan (Maluku Utara), hingga Papeda dan Ikan Kuah Kuning (Papua / Papua Barat Daya).

Daftar provinsi resmi dikelola di `lib/data/models/recipe_region.dart` (Sumatera 10, Jawa 6, Kalimantan 5, Sulawesi 6, Bali & Nusa Tenggara 3, Maluku & Papua 8). Menambah resep per provinsi **tidak perlu perubahan repository/route** — jumlah per provinsi dihitung dari data.

### 📸 Foto masakan

Foto seed diambil dari **Wikipedia / Wikimedia Commons** — masing-masing berasal dari artikel ensiklopedia masakan terkait, sehingga fotonya sesuai nama hidangan. Kegagalan memuat gambar ditangani widget `DkFoodImage` dengan fallback gradien yang tetap menarik.

## 🏗️ Menjalankan proyek

Prasyarat: Flutter (Dart ^3.12) + Chrome untuk web, atau perangkat/emulator Android.

```bash
flutter pub get

# Web (Chrome)
flutter run -d chrome

# Perangkat Android (cek id via `flutter devices`)
flutter run -d <device-id>
```

> ⚠️ Proyek ini hanya memiliki platform **android** dan **web**. Beberapa perangkat terdeteksi sekaligus, jadi perintah `flutter run` **tanpa `-d`** akan gagal — selalu sertakan `-d`.

> 💡 Jika terminal berada di folder induk, akan muncul `Error: No pubspec.yaml file found` — proyek ada di subfolder `resep_empat/`. Gunakan `cd resep_empat` dulu, atau pakai konfigurasi **Run → Start Debugging (F5)** / task **Terminal → Run Task** yang sudah disiapkan di `.vscode/`.

> ⏳ Kompilasi web pertama (mode debug) bisa memakan 1–3 menit, terutama di laptop ber-RAM kecil. `web/index.html` menampilkan penanda **"Memuat ResepEmpat…"** selama proses itu — tunggu sampai UI muncul.

> 🚫 Jangan membuka `web/index.html` atau `build/web/index.html` langsung lewat file manager/dobel-klik: halaman itu memakai `$FLUTTER_BASE_HREF` dan `flutter_bootstrap.js` yang hanya tersedia lewat server. Selalu jalankan `flutter run -d chrome` (atau layani `build/web` dengan server statis). Bila hanya ingin memastikan build web berhasil tanpa Chrome, jalankan `flutter build web --no-wasm-dry-run` (flag itu menghemat memori saat RAM terbatas).

Branding: web diatur di `web/index.html` + `web/manifest.json` (nama ResepEmpat, `theme-color #E9A200`, latar `#F2EDE0`); label launcher Android di `android/app/src/main/AndroidManifest.xml`.

## 🧪 Pengujian

```bash
flutter analyze   # bersih tanpa lint/error
flutter test      # 23 test: PortionCalculator, FormatUtils, kontrak AuthService,
                  # alur login/reset sandi & masuk Google, tata letak tombol bar
                  # bawah, dan smoke test mode tamu
```

## 🏛️ Arsitektur

```
lib/
├─ main.dart                  # titik masuk: SharedPreferences + LocalDatabase
├─ app/                       # akar aplikasi, routes, dan AuthProvider (akun lokal)
├─ core/
│  ├─ constants/              # konstanta aplikasi (nama, dsb.)
│  ├─ theme/                  # AppColors — token desain (amber/terracotta/krem)
│  ├─ utils/                  # PortionCalculator, FormatUtils (diuji unit)
│  └─ widgets/                # komponen DK: tombol, chip, kartu resep, dialog,
│                             # DkFoodImage & DkAvatar (resolver gambar lintas platform)
├─ data/
│  ├─ models/                 # Recipe, RecipeIngredient, CookingStep, RecipeRegion
│  ├─ repositories/           # RecipeRepository — sumber data resep + origin/region
│  ├─ seed/                   # seed_recipes.dart + province_recipes.dart (38 provinsi)
│  └─ services/               # LocalDatabase (barrel) → _io.dart / _web.dart
└─ features/
   ├─ auth/                   # login & daftar (akun lokal)
   ├─ home/                   # beranda
   ├─ explore_regions/        # Jelajah Nusantara + resep per provinsi
   ├─ search/                 # pencarian resep
   ├─ saved_recipes/          # keranjang tersimpan
   ├─ create_recipe/          # form tulis resep
   ├─ recipe_detail/          # detail resep + mulai masak
   ├─ cooking/                # mode memasak dengan timer & layar aktif
   └─ profile/                # profil pengguna & tentang aplikasi
```

### Penyimpanan lintas platform (conditional import)

`LocalDatabase` adalah *barrel* dengan ekspor kondisional:

```dart
export 'local_database_io.dart'
    if (dart.library.html) 'local_database_web.dart';
```

- **IO (Android)**: file JSON di folder aplikasi (`path_provider`), foto unggahan tersimpan sebagai file.
- **Web**: `SharedPreferences` → `localStorage`, foto unggahan dikonversi ke **data-URL** dan dirender via `MemoryImage`.

`DkFoodImage` menerima URL struktur `dk_image_provider.dart`: di IO (`NetworkImage`/`FileImage`), di web (`NetworkImage`/`MemoryImage` termasuk data-/blob-URL).

### Peta jalan (setelah backend)

Data saat ini hanya lokal. Sinkronisasi lintas perangkat — kontribusi resep antar pengguna, ulasan, dan peringkat — baru aktif setelah backend tersambung; model (`Recipe.toJson/fromJson`) sudah disiapkan untuk serialisasi.

## 📜 Kredit

- Foto masakan: [Wikipedia](https://id.wikipedia.org) / [Wikimedia Commons](https://commons.wikimedia.org) (masing-masing mengikuti lisensi berkasnya).
- Ikon: Material Icons. Tanpa aset font kustom.
