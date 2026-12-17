# Handoff Guide — NexusGame Store 2.0 (UAS Pemrograman Mobile)

Dokumen ini merangkum titik status terakhir proyek agar dapat dilanjutkan oleh pengguna atau agent lain kapan saja tanpa kehilangan konteks.

## 1. Status Branch dan Checkpoint Git

- **Branch kerja:** `uas/nexusgame-store-2.0` (dibuat dari commit UTS `8e6705675774582925e68c427191f8a888e7803b`).
- **Checkpoint berurutan:**
  - `e4dd03c` — M1: Fondasi P0 (katalog penuh, validasi Detail, `GameApiService`).
  - `e6b3983` — M2: Personal Library & **Gate P0 PASS**.
  - `c05f263` — M3: Explore discovery dengan filter/sorting independen.
  - `a86d850` — M4: Convenience P1 (Riwayat, Game Serupa, Website) & **Gate P1 PASS**.
  - `f9c3915` — M5: Game Comparison P2 & **Gate P2 PASS**.
  - `bf72e95` — M6/M7: Dokumentasi awal & handoff.
  - `4eaacd1` — Prioritas 1: Perbaikan tombol `+` GamePickerPage, pembaruan 12 screenshot Android 17, dan ekspor PDF `docs/LAPORAN_UAS_NexusGame_Store_2.0.pdf`.
  - `19a3b22` — Prioritas 2: Kontras tema (`snackBarTheme`, `outlinedButtonTheme`, `chipTheme`, `ReadMoreText`), edge case Comparison/tanggal, dan pembaruan `README.md`.
- **Remote Git:**
  - `origin` → `https://github.com/nailulgh/UTS_Teory_Game_App` (repo UTS asli; `main` di `31be5b5` hanya menambahkan tautan ke repo UAS).
  - `uas` → `https://github.com/nailulgh/UAS_Pemrograman_Mobile_NexusGame_2.0.0.git` (repo UAS public; branch `main` dan `uas/nexusgame-store-2.0`).
- **File lokal yang sengaja tidak di-commit (referensi/arsip):**
  - `MASTER_PROMPT_CODEX_NexusGame_Store_2.0.md`
  - `PRD_NexusGame_Store_2.0_v1.2_Final.md`
  - `UAS Pemrograman Mobile.pdf`
  - `UTS_Teory_Game_App-main.zip`

## 2. Lingkungan & Tooling Lokal

- **Penting:** Wrapper sistem `/usr/bin/flutter` di mesin ini memiliki cache AUR yang tidak sinkron. Gunakan salinan SDK lokal proyek:
  - Flutter: `.dart_tool/tooling/flutter/bin/flutter` (Flutter 3.50.3)
  - Dart: `.dart_tool/tooling/flutter/bin/dart` (Dart 3.14.3)
- **Android SDK & Emulator:** Android SDK 36, `adb`, emulator Android 17 API 37 (`emulator-5554`).
- **Build Gradle:** Jangan menjalankan dua `flutter build apk` secara bersamaan karena memicu benturan cache Kotlin; jalankan berurutan.

## 3. Ringkasan Arsitektur (P0 + P1 + P2)

- **Entry & DI (`lib/main.dart`):** Satu `GameApiService`, satu `CatalogViewModel`, dua `LibraryViewModel` (`CollectionKind.favorites` di `nexusgame.library.v1` dan `CollectionKind.history` di `nexusgame.history.v1`), satu `ComparisonViewModel`, dan `ValueNotifier<MainTab>`.
- **Shell (`lib/view/main_shell.dart`):** `IndexedStack` + Material 3 `NavigationBar` (4 tab: `Home`, `Explore`, `Library`, `Compare`). Back sistem pada tab non-Home kembali ke Home.
- **Routes:** `/` (`MainShell`), `/detail` (`Detail`), `/compare/select` (`GamePickerPage`).
- **Logic murni:**
  - `lib/util/discovery.dart`: `gameGenres`, `gamePlatforms`, `parseReleaseDate`, `discoverGames`, `similarGames`.
  - `lib/util/comparison_parser.dart`: `parseCapacity`, `compareCapacities`, `compareReleaseDates`.
  - `lib/service/url_opener.dart`: `validGameWebsite`, `openGameWebsite`.

## 4. Bukti Verifikasi Terakhir

Semua perintah dijalankan setelah edit kode terakhir:

- `.dart_tool/tooling/flutter/bin/dart format --output=none --set-exit-if-changed lib test` → **PASS** (31 file).
- `.dart_tool/tooling/flutter/bin/flutter analyze --no-pub` → **PASS** (0 issues).
- `.dart_tool/tooling/flutter/bin/flutter test --no-pub` → **PASS** (27/27 lulus).
- `.dart_tool/tooling/flutter/bin/flutter build apk --debug --no-pub` → **PASS** (`build/app/outputs/flutter-apk/app-debug.apk`).
- Uji manual pada `emulator-5554` (Android 17 API 37) → **PASS** untuk P0, P1, dan P2 dengan bukti tangkapan layar di `docs/screenshots/`.

## 5. Langkah Tersisa Sebelum Pengumpulan (Manual oleh Pengguna)

1. Unggah `docs/LAPORAN_UAS_NexusGame_Store_2.0.pdf` ke Google Drive dengan izin akses **Anyone with the link (Viewer)**.
2. Uji kedua tautan (`https://github.com/nailulgh/UAS_Pemrograman_Mobile_NexusGame_2.0.0` & Google Drive viewer) dari sesi incognito/tanpa login sebelum tenggat Jumat, 18 Desember 2026, pukul 23.59 WIB.
