# 🍽️ Meal Planner

Aplikasi mobile (Flutter) untuk mencari resep makanan dan menyusun **perencana makan mingguan** (Senin–Minggu × Sarapan/Makan Siang/Makan Malam). Dibuat sebagai proyek mata kuliah Pemrograman Aplikasi Berbasis Perangkat Bergerak (PAPB).

## ✨ Fitur

- **Jelajah resep** — daftar resep dari [TheMealDB](https://www.themealdb.com/api.php) lengkap dengan gambar.
- **Pencarian resep** — cari berdasarkan nama.
- **Filter kategori** — pilih kategori lewat daftar horizontal berbentuk ikon bulat.
- **Detail resep** — foto, bahan beserta takaran, dan instruksi memasak.
- **Meal planner mingguan**
  - Tambahkan resep ke slot hari + waktu makan (Breakfast / Lunch / Dinner) lewat bottom sheet.
  - Tampilan per hari menggunakan `ExpansionTile` dengan tiga seksi waktu makan.
  - Ubah atau hapus resep yang sudah direncanakan.
  - Tap item untuk membuka detail resep.
  - Data planner disimpan lokal di **SQLite**.
- **Kebijakan privasi** — dapat diakses lewat ikon di AppBar halaman beranda.
- **Responsif** — ukuran UI diskalakan berdasarkan lebar layar (referensi 384 dp).

## 🧰 Teknologi

| Bagian | Teknologi |
| --- | --- |
| Framework | Flutter (Dart) |
| State management | [Riverpod](https://riverpod.dev) (`flutter_riverpod`) |
| HTTP client | `http` |
| Database lokal | `sqflite` |
| Font | `google_fonts`, Nunito, DM Sans |
| Ikon aplikasi | `flutter_launcher_icons` |
| Sumber data resep | TheMealDB API |

## 🗂️ Struktur Proyek

> Sesuaikan dengan struktur folder di repositori kamu.

```
meal_plan_app/
└── lib/
    ├── config/            # AppConfig (ENV, BASE_URL, DB_NAME)
    ├── database/          # Helper SQLite (planner)
    ├── models/            # Meal, Category, FilterMeal, PlannerModel
    ├── services/          # MealApi (TheMealDB)
    ├── controllers/       # Provider Riverpod (recipe_controller, planner)
    ├── screens/           # HomeScreen, DetailScreen, PlannerScreen
    └── widgets/           # PlannerSheet, dll.
```

### Model data planner

| Kolom | Keterangan |
| --- | --- |
| `idPlanner` | Primary key entri planner (dipakai untuk edit/hapus) |
| `idRecipe` | ID resep dari TheMealDB |
| `title` | Nama resep |
| `imageUrl` | URL thumbnail resep |
| `day` | Enum `Day` (Monday–Sunday) |
| `mealType` | Enum `MealType` (Breakfast, Lunch, Dinner) |

## 🚀 Menjalankan Proyek

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Android Studio / VS Code dengan plugin Flutter
- Emulator atau perangkat Android

### Langkah

```bash
# 1. Clone repositori
git clone https://github.com/orianadienta/papb-meal-planner.git
cd papb-meal-planner/meal_plan_app

# 2. Install dependensi
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

Jika proyek memakai file konfigurasi environment:

```bash
flutter run --dart-define-from-file=config/dev.json
```

### Build rilis (Android)

```bash
flutter build apk --release
# atau untuk Play Store
flutter build appbundle --release
```

- Application ID: `com.mealplanner.app`
- Nama aplikasi: **Meal Plan**
- Pastikan izin `INTERNET` ada di `android/app/src/main/AndroidManifest.xml`.

## 🔒 Kebijakan Privasi

Halaman kebijakan privasi di-host lewat GitHub Pages:
`https://github.com/orianadienta/mealplanner-privacy/deployments/github-pages`

## 📸 Tangkapan Layar

<p align="center">
  <img src="home.jpeg" alt="Halaman Home" width="30%" />
  <img src="detail.jpeg" alt="Halaman Detail Resep" width="30%" />
  <img src="plan.jpeg" alt="Halaman Planner" width="30%" />
</p>

| Home | Detail | Plan |
| --- | --- | --- |
| Jelajah, cari, dan filter kategori resep | Foto, bahan, dan instruksi memasak | Jadwal makan Senin–Minggu |

## 🗺️ Rencana Pengembangan
- [ ] Daftar belanja otomatis dari bahan resep yang direncanakan

## 🙏 Kredit

- Data resep: [TheMealDB](https://www.themealdb.com)

## 📄 Lisensi

Proyek ini dibuat untuk keperluan pembelajaran.
