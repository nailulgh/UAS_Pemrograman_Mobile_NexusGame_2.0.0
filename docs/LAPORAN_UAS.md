# Pengembangan Aplikasi NexusGame Store Berbasis Flutter dengan Personal Library, Eksplorasi Game, dan Perbandingan Spesifikasi melalui REST API

**Mata kuliah** Pemrograman Mobile
**Penyusun** Muhammad Nailul Ghufron Majid (240605110160)
**Program studi** Teknik Informatika, Fakultas Sains dan Teknologi
**Perguruan tinggi** Universitas Islam Negeri Maulana Malik Ibrahim Malang
**Tahun** 2026

Draf laporan final (cakupan P0 + P1 + P2). Konfirmasi identitas dan tambahkan logo fakultas sebelum ekspor ke PDF.

## BAB I. Pendahuluan

### 1.1 Latar belakang dan gambaran aplikasi

NexusGame Store adalah aplikasi Android berbasis Flutter/Dart yang menampilkan katalog game *free-to-play* dari REST API FreeToGame. Pada versi UTS, pengguna sudah dapat menelusuri katalog, mencari judul/genre/pengembang, menyaring kategori genre, dan membuka rincian game. Namun, versi UTS masih memiliki batasan tampilan 35 item, belum menyimpan favorit/riwayat secara persisten, belum memiliki filter platform serta pengurutan lanjutan, dan belum mendukung perbandingan spesifikasi antar-game secara langsung.

Pengembangan UAS NexusGame Store 2.0 melanjutkan basis kode UTS menjadi aplikasi multi-halaman terintegrasi dengan penyimpanan lokal persisten, fitur discovery lanjutan, dan modul perbandingan spesifikasi minimum berbasis parser deterministik.

### 1.2 Fitur aplikasi

1. **Home (UTS + P0):** mempertahankan *carousel* Game Unggulan, pencarian judul/genre/developer, chip genre lokal, serta menampilkan seluruh katalog tanpa batas 35 item dengan aksi cepat Favorit, Bandingkan, dan tautan *Jelajahi*.
2. **Explore (P1):** halaman discovery terpisah dengan daftar genre dinamis dari katalog aktual, filter platform gabungan (*PC*, *Browser*, *Lainnya*), pengurutan (*Urutan API*, *Terbaru*, *Terlama*, *A–Z*, *Z–A*), dan panel filter bottom sheet (*Terapkan*, *Reset*, *Batal*).
3. **Personal Library & Riwayat (P0 + P1):** menyimpan koleksi **Favorit** (`nexusgame.library.v1`) dan **Riwayat** kunjungan (`nexusgame.history.v1`, maksimal 50 ID unik) secara lokal, mendukung pencarian independen, penghapusan satuan/massal terkonfirmasi, serta tampilan offline setelah aplikasi dimulai ulang.
4. **Detail Game (UTS + P0 + P1):** menampilkan cover, metadata, deskripsi *expand/collapse*, galeri tangkapan layar, spesifikasi minimum (dengan status jujur jika tidak tersedia), tombol **Website game** tervalidasi HTTP/HTTPS, serta hingga enam rekomendasi **Game Serupa**.
5. **Game Comparison & Game Picker (P2):** membandingkan tepat dua game unik (*Slot A* dan *Slot B*), memuat detail paralel per slot, serta menghitung selisih RAM, storage, dan tanggal rilis hanya bila data valid tanpa membuat penilaian performa atau "pemenang terbaik".

## BAB II. Pembahasan

### 2.1 Persiapan proyek dan package

Proyek dilanjutkan dari commit UTS `8e67056` pada branch lokal `uas/nexusgame-store-2.0` menggunakan Flutter 3.50.3 dan Dart 3.14.3. Package yang digunakan dalam proyek:

- `http`: permintaan HTTPS ke endpoint FreeToGame dengan timeout eksplisit 15 detik.
- `json_annotation`, `json_serializable`, `build_runner`: model dan generator serialisasi JSON untuk `DetailGame`.
- `readmore`: ringkas dan perluas deskripsi game pada halaman Detail.
- `material_ui`: komponen Material 3 dan tema Obsidian Gaming Dark (`lib/core/app_theme.dart`).
- `shared_preferences`: persistensi snapshot JSON lokal berversi untuk Favorit dan Riwayat.
- `url_launcher`: pembukaan URL website game HTTP/HTTPS pada browser eksternal (`lib/service/url_opener.dart`).

### 2.2 Desain antarmuka pengguna

`MainShell` (`lib/view/main_shell.dart`) menggunakan `IndexedStack` dan `NavigationBar` dengan empat destinasi: **Home**, **Explore**, **Library**, dan **Compare**. Rute pendukung `/detail` dan `/compare/select` dibuka di atas shell yang sama sehingga posisi tab, pencarian, dan state perbandingan tetap terjaga saat pengguna kembali.

Bukti tangkapan layar aktual pada emulator Android 17 (`emulator-5554`) tersimpan di [docs/screenshots](screenshots/):

- `baseline-uts-android.png`: tampilan baseline UTS pembanding.
- `00-library-kosong-android.png` & `03-library-android.png`: Library kosong dan terisi favorit.
- `01-home-android.png`, `02-detail-android.png`, `04-detail-offline-android.png`, `05-library-layar-sempit-android.png`: pengujian P0 (normal, offline, layar sempit 320 dp).
- `06-explore-android.png`, `07-riwayat-android.png`, `08-detail-p1-android.png`: pengujian P1 (Explore, Riwayat, Website & Game Serupa).
- `09-compare-android.png`, `10-game-picker-android.png`: pengujian P2 (perbandingan dua game dan Game Picker).

### 2.3 Implementasi dan integrasi fitur baru

Navigasi kartu dan detail memakai named routes dengan validasi argumen dan kontrol state bersama pada `MyApp` (`lib/main.dart`):

```dart
Navigator.of(context).pushNamed('/detail', arguments: id);
```

[GameApiService](../lib/viewmodel/fetchgame.dart) memvalidasi status HTTP 200, tipe JSON, dan kecocokan ID detail agar argumen yang salah tidak memuat data fallback:

```dart
final data = await _get('game', {'id': id.toString()});
if (data is! Map<String, dynamic> || data['id'] != id) throw _badData;
```

[LibraryViewModel](../lib/viewmodel/library_viewmodel.dart) mengelola persistensi Favorit (`nexusgame.library.v1`) dan Riwayat (`nexusgame.history.v1`) menggunakan antrean write berseri agar operasi cepat tidak menimbulkan *lost update* serta tetap aman jika schema korup.

[discovery.dart](../lib/util/discovery.dart) menangani filter gabungan AND, sorting deterministik, validasi kalender ISO, serta rekomendasi *Game Serupa*.

[comparison_parser.dart](../lib/util/comparison_parser.dart) melakukan normalisasi kapasitas RAM/storage berbasis konvensi desimal (MB/GB/TB) secara konservatif dan [ComparisonViewModel](../lib/viewmodel/comparison_viewmodel.dart) memakai token `generation` per slot untuk mengabaikan respons *stale* saat slot diganti atau di-reset.

### 2.4 Pengujian aplikasi

Seluruh pengujian otomatis berjalan secara deterministik menggunakan `MockClient` dan `MemoryStore` tanpa ketergantungan jaringan langsung:

- `flutter analyze --no-pub`: 0 issues.
- `flutter test --no-pub`: **25/25 test PASS** (mencakup regression P0, Personal Library, Explore, Riwayat, Game Serupa, Website URL validator, parser kapasitas/tanggal, ComparisonViewModel, serta layout layar sempit 320 dp dengan *text scaling* 1,6–1,8).
- Uji manual pada emulator Android 17 API 37 (`emulator-5554`): katalog live 419 game, filter PC 357 game, persistensi favorit & riwayat lintas `am force-stop`, state offline, serta perbandingan `Overwatch` vs `PUBG: BATTLEGROUNDS` (RAM 6 GB vs 8 GB, Storage 50 GB vs 40 GB available space, selisih tanggal rilis 265 hari).

Rincian lengkap skenario dan log pengujian tercatat di [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

## BAB III. Penutup

### 3.1 Kesimpulan

Pengembangan NexusGame Store 2.0 telah menyelesaikan seluruh cakupan wajib **P0** (Personal Library dan perbaikan fondasi UTS), **P1** (Explore, Riwayat, Game Serupa, Website game), dan **P2** (Game Comparison dengan parser kapasitas serta tanggal tervalidasi). Seluruh pemeriksaan statis (`flutter analyze`), 25 pengujian otomatis (`flutter test`), build APK debug, dan verifikasi perangkat Android 17 dinyatakan lulus.

### 3.2 Saran

Pengembangan lanjutan dapat menambah pengujian integrasi otomatis pada perangkat Android fisik dengan variasi resolusi layar serta mekanisme caching detail sementara selama sesi aktif untuk mengurangi pemanggilan ulang endpoint `/game` saat pengguna sering berpindah antar-halaman.

## Daftar pustaka

- Flutter. [Dokumentasi Flutter](https://docs.flutter.dev/).
- Dart. [Dokumentasi Dart](https://dart.dev/).
- Flutter. [Material UI](https://pub.dev/packages/material_ui).
- Flutter. [Shared Preferences](https://pub.dev/packages/shared_preferences).
- Flutter. [URL Launcher](https://pub.dev/packages/url_launcher).
- Dart. [HTTP](https://pub.dev/packages/http).
- Dart. [JSON Serializable](https://pub.dev/packages/json_serializable).
- Readmore. [Dokumentasi package](https://pub.dev/packages/readmore).
- FreeToGame. [Dokumentasi REST API](https://www.freetogame.com/api-doc).
