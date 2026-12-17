# Status implementasi NexusGame Store 2.0

## M0 — Baseline

- Tanggal 16 Desember 2026 WIB. Branch lokal `uas/nexusgame-store-2.0` dibuat dari commit UTS `8e6705675774582925e68c427191f8a888e7803b`.
- Flutter 3.50.3 dan Dart 3.14.3 melalui salinan SDK lokal di `.dart_tool/tooling/flutter`. Wrapper sistem gagal karena cache AUR tidak sinkron. Constraint Dart tetap `^3.13.2`.
- `flutter doctor -v` dan `flutter devices` PASS. SDK Android 36, JBR 25 dan emulator Android 17 API 37 `emulator-5554`. Doctor mencatat dua instalasi ADB.
- `flutter pub get --offline` baseline FAIL karena cache paket belum lengkap. `flutter pub get` PASS. `flutter analyze` baseline menghasilkan empat info deprecation impor Material.
- Curl ke endpoint katalog dan Detail ID 540 menghasilkan HTTP 200.
- Baseline `flutter test --no-pub` PASS 1/1. `flutter run -d emulator-5554 --debug --no-pub --no-resident` FAIL sebelum instalasi. AGP 9.1.0 berada di bawah minimum Flutter 3.50.3 (9.1.1). Gradle 9.3.1 juga memicu peringatan kompatibilitas.

## M1 — Fondasi P0

- Katalog penuh dengan satu controller, kategori Home lokal, carousel berlabel Game Unggulan, dan filter gabungan. Detail tetap memakai `/detail`, dengan validasi ID, back di setiap state, status/metadata asli dan pesan ketika spesifikasi atau galeri kosong.
- Service bertipe, timeout 15 detik dan error terklasifikasi. `detailgame.g.dart` dibuat ulang oleh `build_runner`. Runner melaporkan bahwa flag `--delete-conflicting-outputs` sudah tidak digunakan. Constraint `json_annotation` diselaraskan ke 4.12.
- Tema Obsidian tetap Material 3 melalui package Flutter resmi `material_ui`. Pembaruan impor diperlukan untuk menghilangkan deprecation dari SDK aktual.
- `flutter pub get`, `dart format lib test`, `flutter analyze --no-pub` PASS. `flutter test --no-pub` PASS 5/5 (T01–T05). Shell Home–Library disambungkan pada M2.

## M2 — Personal Library dan gate P0

- Favorit menggunakan `SharedPreferencesAsync` pada `nexusgame.library.v1`. Payload JSON memakai `schemaVersion: 1`, array `favorites`, `game` ringkas dan `addedAt` UTC. Satu antrean write, tanpa pembaruan UI optimistis. Snapshot rusak dapat dicoba baca ulang atau direset setelah konfirmasi.
- Shell IndexedStack untuk Home dan Library. Tombol kembali Android dari Library membuka Home. Status favorit dibagikan antara kartu Home, Library dan Detail. Android Auto Backup dinonaktifkan untuk koleksi lokal.
- `flutter test --no-pub` PASS 11/11 (T01–T09, T15–T16 dan T25 aspek P0). `flutter analyze --no-pub` PASS tanpa temuan.
- Build Android memakai Gradle 9.5.0, AGP 9.3.1 dan plugin Kotlin 2.4.20, sesuai template SDK yang dipakai untuk validasi.
- `flutter build apk --debug --no-pub` menghasilkan `build/app/outputs/flutter-apk/app-debug.apk`. Percobaan pertama menjalankan dua build dengan SDK yang sama dan memicu benturan cache Kotlin. Build diteruskan secara berurutan dan build ulang lulus.
- `flutter run -d emulator-5554 --debug --no-pub --no-resident --use-application-binary build/app/outputs/flutter-apk/app-debug.apk` menginstal dan menjalankan aplikasi. Katalog live saat pengujian berisi 419 game.
- Screenshot pembanding UTS berasal dari kode baseline dalam salinan sementara. Salinan memakai konfigurasi Android kompatibel dan sufiks ID instalasi `.baseline` agar dapat berdampingan pada emulator.
- Inspeksi screenshot menemukan teks hitam pada chip genre terpilih. Label dan ikon terpilih sekarang memakai putih pada violet dengan rasio 5,70:1. Rasio teks utama pada latar 18,03:1, metadata pada kartu 6,44:1, dan aksen sekunder pada surface elevated 5,36:1.

| Uji manual Android 17 | Hasil aktual | Status |
|---|---|---|
| M-T01 | Katalog live 419 game. Pencarian Overwatch dengan chip Menembak menghasilkan satu kartu. Detail, spesifikasi, galeri dan kembali berfungsi. | PASS |
| M-T02 | Simpan Overwatch dari Home dan PUBG dari Detail. Library menampilkan dua entri. | PASS |
| M-T03 | Dua entri pulih setelah force stop. Hapus PUBG, force stop, buka lagi, dan Overwatch tetap satu-satunya entri. | PASS |
| M-T04 | Setelah jaringan emulator dinonaktifkan dan aplikasi dimulai ulang, Library tetap menampilkan Overwatch. Detail menampilkan pesan jaringan, Coba lagi dan Kembali. | PASS |
| M-T09 | Lebar 320 dp dengan skala teks 1,5. Library dapat dibaca dan Detail bisa digulir sampai spesifikasi. | PASS |
| M-T16 (P0) | Tab Home dan Library, CTA Library kosong, aksi favorit dan kembali sistem berfungsi. | PASS |

Bukti visual berada di [docs/screenshots](screenshots/). Gate teknis **P0 PASS** untuk FR-01–17 dan FR-30–34. M3 dapat dimulai.

## M3 — Explore

- Explore memakai katalog bersama, query independen, genre dari data aktual, filter platform gabungan, dan urutan deterministik. Urutan tanggal menempatkan tanggal kosong atau tidak valid di akhir. Filter sheet memiliki draft yang hanya diterapkan melalui tombol Terapkan.
- Home mempertahankan chip penyaring lokal dan menyediakan CTA Jelajahi. Shell memakai tiga destinasi dan Library kosong mengarahkan pengguna ke Explore.
- `flutter analyze --no-pub` PASS. `flutter test --no-pub` PASS 13/13, termasuk T17/T22 dan regresi P0. Uji perangkat P1 dicatat pada M4.

## M4 — Convenience P1 dan gate teknis P1

- Riwayat kunjungan disimpan pada key terpisah `nexusgame.history.v1` melalui `LibraryViewModel` (`CollectionKind.history`), dicatat otomatis saat Detail valid berhasil dimuat, dedup ID, urut terbaru, batas maksimal 50 entri, pencarian terpisah dari Favorit, hapus satuan, dan hapus semua dengan dialog konfirmasi.
- Rekomendasi **Game Serupa** memakai fungsi deterministik `similarGames` (§7.4) dari katalog bersama tanpa permintaan Detail tambahan.
- CTA **Website game** memvalidasi URL HTTP/HTTPS lewat `validGameWebsite` sebelum membuka browser eksternal melalui `url_launcher` (`url_opener.dart`) dengan `<queries>` HTTP/HTTPS pada `AndroidManifest.xml`.
- `dart format lib test` PASS. `flutter analyze --no-pub` PASS tanpa temuan. `flutter test --no-pub` PASS 21/21 (T01–T09, T15–T23, T25 P0/P1).
- `flutter build apk --debug --no-pub` PASS (`build/app/outputs/flutter-apk/app-debug.apk`).
- Uji manual pada `emulator-5554` (Android 17 API 37): Explore memuat 419 game dan filter PC menghasilkan 357 hasil; Detail Overwatch menampilkan `Website game` dan `Game Serupa`; Riwayat mencatat kunjungan Overwatch dengan timestamp lokal dan bertahan setelah `am force-stop`.
- Bukti screenshot P1: [06-explore-android.png](screenshots/06-explore-android.png), [07-riwayat-android.png](screenshots/07-riwayat-android.png), [08-detail-p1-android.png](screenshots/08-detail-p1-android.png).
- Gate teknis **P1 PASS** untuk FR-35–46 dan regresi P0. M5 (Game Comparison P2) dapat dimulai.

## M5 — Game Comparison P2 dan gate teknis P2

- `lib/util/comparison_parser.dart` mengimplementasikan `parseCapacity`, `compareCapacities`, dan `compareReleaseDates` sesuai §7.2 (konvensi desimal MB/GB/TB, penolakan nilai ambigu/negatif/GiB/range, label perkiraan lintas unit, format selisih `< 1 MB` tanpa pembulatan nol, dan validasi kalender ISO UTC).
- `lib/viewmodel/comparison_viewmodel.dart` mengelola tepat dua slot unik (`slotA`, `slotB`), fetch paralel per slot, penolakan duplikat, proteksi `generation` untuk mengabaikan respons stale saat slot diganti atau di-reset, serta retry per slot tanpa menghilangkan slot lain.
- `lib/view/game_picker.dart` (`/compare/select`), `lib/view/compare.dart`, dan `lib/widgets/compare_button.dart` terhubung ke `MainShell` (4 destinasi: Home, Explore, Library, Compare) serta aksi tambah dari Home, Explore, Library, dan Detail.
- `dart format lib test` PASS. `flutter analyze --no-pub` PASS tanpa temuan. `flutter test --no-pub` PASS 25/25 (mencakup T01–T25 P0/P1/P2 termasuk `test/comparison_test.dart`).
- `flutter build apk --debug --no-pub` PASS (`build/app/outputs/flutter-apk/app-debug.apk`, 15,1s).
- Uji manual pada `emulator-5554` (Android 17 API 37): Picker menampilkan status `Sudah dipilih di slot lain` untuk game aktif di Slot A (`Overwatch`); perbandingan `Overwatch` vs `PUBG: BATTLEGROUNDS` menampilkan `Overwatch membutuhkan 2 GB lebih sedikit` (RAM 6 GB vs 8 GB), `PUBG: BATTLEGROUNDS membutuhkan 10 GB lebih sedikit` (Storage 50 GB vs 40 GB available space), dan `Overwatch dirilis lebih baru (265 hari)` (2022-10-04 vs 2022-01-12).
- Bukti screenshot P2: [09-compare-android.png](screenshots/09-compare-android.png), [10-game-picker-android.png](screenshots/10-game-picker-android.png).
- Gate teknis **P2 PASS** untuk FR-18–29 serta regresi P0/P1.

## M6 & M7 — QA akhir dan dokumentasi

- Pemeriksaan akhir setelah seluruh perubahan kode:
  - `.dart_tool/tooling/flutter/bin/dart format --output=none --set-exit-if-changed lib test` PASS (31 file, 0 perubahan).
  - `.dart_tool/tooling/flutter/bin/flutter analyze --no-pub` PASS (0 issues).
  - `.dart_tool/tooling/flutter/bin/flutter test --no-pub` PASS (27/27 lulus).
  - `.dart_tool/tooling/flutter/bin/flutter build apk --debug --no-pub` PASS (`build/app/outputs/flutter-apk/app-debug.apk`).
- Dokumentasi diperbarui: [README.md](../README.md), [LAPORAN_UAS.md](LAPORAN_UAS.md), [LAPORAN_UAS_NexusGame_Store_2.0.pdf](LAPORAN_UAS_NexusGame_Store_2.0.pdf), [HANDOFF.md](HANDOFF.md), dan dokumen ini.
- Publikasi GitHub: remote `uas` mengarah ke `https://github.com/nailulgh/UAS_Pemrograman_Mobile_NexusGame_2.0.0.git` (branch `main` dan `uas/nexusgame-store-2.0`), sementara repo UTS asli (`origin` → `https://github.com/nailulgh/UTS_Teory_Game_App`, branch `main` @ `31be5b5`) tetap utuh dan hanya menambahkan tautan ke repo UAS di `README.md`.
- Pekerjaan pengumpulan terpisah (manual oleh pengguna): mengunggah `docs/LAPORAN_UAS_NexusGame_Store_2.0.pdf` ke Google Drive dengan akses **Anyone with the link (Viewer)** dan memverifikasi tautan di jendela incognito.
