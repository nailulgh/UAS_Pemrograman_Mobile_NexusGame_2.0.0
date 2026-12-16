# NexusGame Store 2.0.0

Aplikasi Android untuk menelusuri game free-to-play melalui REST API [FreeToGame](https://www.freetogame.com/api-doc). Proyek UAS Pemrograman Mobile ini melanjutkan [NexusGame Store versi UTS](https://github.com/nailulgh/UTS_Teory_Game_App) dari commit `8e67056` pada branch `uas/nexusgame-store-2.0` dan dipublikasikan pada repository [UAS_Pemrograman_Mobile_NexusGame_2.0.0](https://github.com/nailulgh/UAS_Pemrograman_Mobile_NexusGame_2.0.0).

**Muhammad Nailul Ghufron Majid (240605110160)**
Teknik Informatika · Fakultas Sains dan Teknologi · UIN Maulana Malik Ibrahim Malang

## Fitur (P0 + P1 + P2)

- **Home (UTS + P0):** mempertahankan carousel *Game Unggulan*, pencarian judul/genre/developer, filter genre lokal, serta seluruh hasil katalog (tanpa batas 35 item) dengan tombol cepat Favorit, Bandingkan, dan CTA *Jelajahi*.
- **Explore (P1):** halaman discovery independen dengan kategori genre dinamis dari katalog, filter platform gabungan (*PC*, *Browser*, *Lainnya*), sorting deterministik (*Urutan API*, *Terbaru*, *Terlama*, *A–Z*, *Z–A*), panel filter bottom sheet (*Terapkan*, *Reset*, *Batal*), dan grid adaptif.
- **Library & Riwayat (P0 + P1):** menyimpan koleksi **Favorit** (`nexusgame.library.v1`) dan **Riwayat** kunjungan (`nexusgame.history.v1`, maksimal 50 entri unik) secara lokal lewat `shared_preferences`. Mendukung pencarian terpisah, hapus satuan, hapus semua terkonfirmasi, dan tetap terbaca saat offline atau setelah restart.
- **Detail (UTS + P0 + P1):** menampilkan artwork, metadata, deskripsi expand/collapse, galeri tangkapan layar, spesifikasi minimum (dengan pesan jujur saat data kosong), **Website game** eksternal tervalidasi HTTP/HTTPS, dan rekomendasi **Game Serupa** deterministik hingga 6 kandidat tanpa fetch detail tambahan.
- **Compare & Game Picker (P2):** membandingkan tepat dua game unik (*Slot A* dan *Slot B*) dengan *Game Picker* yang mencegah duplikasi, fetch detail paralel per slot dengan proteksi respons *stale*, parser konservatif RAM/storage (satuan desimal MB/GB/TB) serta tanggal rilis ISO UTC, tanpa klaim performa atau "pemenang terbaik".
- **Navigasi terintegrasi:** `MainShell` dengan `IndexedStack` dan `NavigationBar` (*Home*, *Explore*, *Library*, *Compare*) menjaga state tab saat berpindah halaman atau kembali dari `/detail` dan `/compare/select`.

## Tampilan Aplikasi (Android 17)

| Home (4-Tab) | Explore | Detail Game | Compare |
|---|---|---|---|
| ![Home](docs/screenshots/01-home-android.png) | ![Explore](docs/screenshots/06-explore-android.png) | ![Detail](docs/screenshots/08-detail-p1-android.png) | ![Compare](docs/screenshots/09-compare-android.png) |

## Menjalankan di Android

Validasi menggunakan Flutter 3.50.3, Dart 3.14.3, Android SDK 36, dan emulator Android 17 API 37 (`emulator-5554`).

```bash
flutter pub get
flutter devices
flutter run
```

Untuk verifikasi pengembangan dari root proyek:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

> **Catatan lingkungan lokal:** Jika `flutter` atau `dart` pada PATH sistem tidak tersedia, gunakan salinan SDK lokal proyek melalui `.dart_tool/tooling/flutter/bin/flutter` dan `.dart_tool/tooling/flutter/bin/dart` (mis. dengan flag `--no-pub` saat offline).

APK debug hasil build berada di `build/app/outputs/flutter-apk/app-debug.apk`. Jika anotasi model berubah, regenerasi dengan `dart run build_runner build --delete-conflicting-outputs`.

## Teknologi

| Package | Penggunaan |
|---|---|
| Flutter, Dart, `material_ui` | Material 3, tema Obsidian Gaming Dark, `NavigationBar` dan state via `ChangeNotifier`. |
| `http` | Permintaan FreeToGame katalog dan Detail dengan timeout 15 detik serta klasifikasi error. |
| `json_annotation`, `json_serializable`, `build_runner` | Model dan generator serialisasi JSON untuk `DetailGame`. |
| `readmore` | Perluas dan ringkas deskripsi pada Detail. |
| `shared_preferences` | Persistensi snapshot lokal berversi untuk Favorit dan Riwayat (timestamp UTC). |
| `url_launcher` | Pembukaan `game_url` HTTP/HTTPS tervalidasi pada browser eksternal. |
| `flutter_test` | 25 unit dan widget test deterministik dengan HTTP tiruan dan penyimpanan palsu. |

## Keterbatasan & Catatan Data

- Katalog, halaman Detail, tab Compare (saat memuat detail slot), dan gambar eksternal memerlukan koneksi internet.
- Spesifikasi minimum, status, dan URL berasal langsung dari FreeToGame; data yang kosong, ambigu, atau tidak berformat standar ditampilkan apa adanya sebagai "Tidak dapat dibandingkan" pada ringkasan selisih tanpa imputasi.

## Dokumentasi & Bukti

- [Status implementasi dan hasil QA aktual](docs/IMPLEMENTATION_STATUS.md)
- [Draf laporan UAS](docs/LAPORAN_UAS.md)
- [Panduan handoff & kesiapan pengumpulan](docs/HANDOFF.md)
- Screenshot aktual Android 17 berada di [docs/screenshots](docs/screenshots/).
