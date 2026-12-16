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
