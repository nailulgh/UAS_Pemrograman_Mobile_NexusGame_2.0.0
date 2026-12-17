<div class="cover-page">
  <p class="cover-kicker">LAPORAN UJIAN AKHIR SEMESTER (UAS)</p>
  <p class="cover-course">MATA KULIAH PEMROGRAMAN MOBILE</p>
  <p class="cover-subtitle">(Pengembangan Aplikasi NexusGame Store 2.0 Berbasis Flutter dengan Personal Library, Eksplorasi Game, dan Perbandingan Spesifikasi melalui REST API)</p>

  <div class="cover-lecturer">
    <p><strong>Dosen Pengampu:</strong></p>
    <p>Dr. Agung Teguh Wibowo Almais, S.Kom, M.T</p>
  </div>

  <div class="cover-logo">
    <img src="assets/logo-uin-malang.png" alt="Logo Universitas Islam Negeri Maulana Malik Ibrahim Malang" />
  </div>

  <div class="cover-meta">
    <p>Nama : Muhammad Nailul Ghufron Majid</p>
    <p>NIM : 240605110160</p>
    <p>Mata Kuliah : Pemrograman Mobile</p>
  </div>

  <div class="cover-inst">
    <p>JURUSAN TEKNIK INFORMATIKA</p>
    <p>FAKULTAS SAINS DAN TEKNOLOGI</p>
    <p>UNIVERSITAS ISLAM NEGERI MAULANA MALIK IBRAHIM MALANG</p>
    <p><strong>GANJIL 2026</strong></p>
  </div>
</div>

---

## BAB I. PENDAHULUAN

### 1.1 Latar Belakang dan Gambaran Aplikasi

**NexusGame Store** adalah aplikasi mobile Android berbasis Flutter dan bahasa Dart yang menyajikan katalog game *free-to-play* dari REST API publik [FreeToGame](https://www.freetogame.com/api-doc) (`GET /api/games` dan `GET /api/game?id={id}`). Pada tahap Ujian Tengah Semester (UTS), aplikasi telah memiliki fondasi berupa halaman utama (*Home*) dengan *carousel* game, kolom pencarian, chip filter genre, daftar katalog, serta halaman rincian (*Detail*) yang menampilkan deskripsi, spesifikasi minimum, dan galeri tangkapan layar.

Meskipun demikian, evaluasi terhadap versi UTS menunjukkan beberapa keterbatasan fungsional dan teknis yang perlu disempurnakan untuk kebutuhan penggunaan nyata maupun ketentuan pengembangan berkelanjutan pada Ujian Akhir Semester (UAS):

1. Daftar katalog pada *Home* masih dibatasi maksimal 35 item sehingga sebagian besar data dari API (419 game) tidak dapat diakses.
2. Pelabelan *“Game Populer”* dan *“Game Terbaru”* belum didukung pengurutan yang sesuai, dan argumen rute `/detail` yang tidak valid masih jatuh ke game bawaan ID `540`.
3. Pengguna belum dapat menyimpan game favorit secara permanen maupun melihat riwayat game yang pernah dibuka saat aplikasi dimulai ulang atau dalam kondisi *offline*.
4. Belum tersedia halaman eksplorasi lanjutan (*Explore*) dengan filter platform gabungan dan pengurutan deterministik, akses ke situs resmi game, rekomendasi game serupa, serta modul perbandingan spesifikasi minimum antar-game.

Pengembangan **NexusGame Store 2.0** pada UAS ini mempertahankan seluruh fungsi utama UTS sekaligus mengintegrasikan empat halaman utama (*Home*, *Explore*, *Library*, dan *Compare*) serta dua rute pendukung (`/detail` dan `/compare/select`) dalam satu kerangka navigasi terpadu.

### 1.2 Fitur Aplikasi

#### A. Fitur Utama UTS yang Dipertahankan dan Disempurnakan (P0)

- **Home (Katalog & Pencarian Lokal):** Mempertahankan *carousel* **Game Unggulan**, kolom pencarian *case-insensitive* (berdasarkan judul, genre, dan pengembang), serta chip kategori genre yang tetap menyaring katalog *Home* secara lokal dengan logika `AND`. Pembatasan 35 item dihapus dan diganti dengan *lazy rendering* (`SliverList.builder`) untuk menampilkan seluruh katalog secara lengkap beserta jumlah hasil aktual.
- **Halaman Detail Game (`/detail`):** Menampilkan sampul 16:9, badge genre, platform utuh (tidak mempersempit platform gabungan), status asli (indikator hijau hanya untuk status *Live*), pengembang, penerbit, tanggal rilis, deskripsi *expand/collapse*, spesifikasi minimum (dengan pesan jujur apabila data tidak tersedia dari API), serta galeri tangkapan layar horizontal. Validasi argumen rute mencegah *fallback* ke ID `540`.

#### B. Fitur dan Halaman Baru yang Ditambahkan pada UAS

1. **Personal Library (`LibraryPage` — P0):**
   Halaman koleksi pribadi yang menyimpan snapshot game favorit secara permanen ke penyimpanan lokal (`nexusgame.library.v1`). Pengguna dapat menambah atau menghapus favorit dari *Home*, *Explore*, *Library*, maupun *Detail* dengan status ikon yang tersinkronisasi melalui satu sumber kebenaran (*single source of truth*), mencari koleksi berdasarkan judul/genre/pengembang, serta tetap membaca ringkasan koleksi saat *offline* atau setelah aplikasi dimulai ulang.
2. **Explore (`ExplorePage` — P1):**
   Halaman penemuan game independen yang terpisah dari *state* pencarian *Home*, dapat diakses melalui tab **Explore** maupun tombol **Jelajahi** pada *Home*. Menyediakan daftar kategori genre dinamis dari katalog aktual, filter platform gabungan (*Semua platform*, *PC*, *Browser*, *Lainnya*), pengurutan deterministik (*Urutan API*, *Terbaru*, *Terlama*, *A–Z*, *Z–A*), serta *bottom sheet* filter dengan tombol **Terapkan**, **Reset**, dan **Batal**.
3. **Riwayat Kunjungan, Game Serupa, dan Website Game (P1):**
   - **Segmen Riwayat pada Library:** Mencatat kunjungan secara otomatis setelah halaman *Detail* berhasil dimuat (maksimal 50 ID unik, terbaru di atas, disimpan terpisah pada `nexusgame.history.v1`), lengkap dengan pencarian terpisah, hapus satuan, dan hapus semua terkonfirmasi tanpa memengaruhi favorit.
   - **Game Serupa:** Menampilkan hingga enam rekomendasi game dengan genre sama dan prioritas irisan platform dari katalog yang sudah dimuat tanpa permintaan HTTP tambahan.
   - **Website Game:** Menyediakan tombol pembuka tautan eksternal (`game_url`) yang divalidasi ketat hanya untuk skema `http`/`https` dengan host valid dan menampilkan domain tujuan sebelum dibuka di browser eksternal.
4. **Game Comparison & Game Picker (`ComparePage` & `GamePickerPage` — P2):**
   Membandingkan tepat dua game berbeda (*Slot A* dan *Slot B*) secara berdampingan. Dilengkapi halaman pemilih `/compare/select` dengan pencarian dan pengecualian game yang sudah aktif di slot lain, tombol cepat tambah perbandingan dari seluruh halaman, pengambilan detail paralel per slot dengan proteksi respons *stale*, serta *parser* konservatif untuk menghitung selisih RAM, *storage*, dan tanggal rilis hanya apabila data valid tanpa memberikan skor performa atau label “pemenang terbaik”.

---

## BAB II. PEMBAHASAN

### 2.1 Persiapan Project dan Package

Pengembangan UAS dilanjutkan dari repositori UTS pada commit `8e67056` di branch terpisah `uas/nexusgame-store-2.0` menggunakan **Flutter 3.50.3** dan **Dart 3.14.3** dengan konfigurasi SDK Android 36.

#### Perubahan dan Penambahan Struktur Folder & Berkas Utama

Struktur proyek dipertahankan dengan arsitektur MVVM ringan yang memisahkan `core`, `model`, `service`, `util`, `viewmodel`, `view`, dan `widgets`:

```text
lib/
├── main.dart                        # Diperbarui: DI controller bersama & rute /, /detail, /compare/select
├── core/
│   └── app_theme.dart               # Baru: token tema Obsidian Gaming Dark & NavigationBarTheme
├── model/
│   ├── game.dart                    # Diperbarui: validasi ID/judul, toJson(), matchesQuery()
│   ├── detailgame.dart              # Diperbarui: toleransi null/opsional, toSummary()
│   └── detailgame.g.dart            # Diregenerasi oleh build_runner
├── service/
│   ├── snapshot_store.dart          # Baru: abstraksi SnapshotStore & PreferencesSnapshotStore
│   └── url_opener.dart              # Baru: validGameWebsite() & adapter openGameWebsite()
├── util/
│   ├── discovery.dart               # Baru: filter, sort, parseReleaseDate(), similarGames()
│   └── comparison_parser.dart       # Baru: parseCapacity(), compareCapacities(), compareReleaseDates()
├── viewmodel/
│   ├── fetchgame.dart               # Diperbarui: GameApiService bertipe, timeout 15s, klasifikasi error
│   ├── catalog_viewmodel.dart       # Baru: state katalog bersama (CatalogViewModel)
│   ├── library_viewmodel.dart       # Baru: persistensi Favorit & Riwayat + antrean write serial
│   └── comparison_viewmodel.dart    # Baru: 2 slot unik, fetch paralel, token generation anti-stale
├── view/
│   ├── main_shell.dart              # Baru: IndexedStack + NavigationBar (4 destinasi) + PopScope
│   ├── home.dart                    # Diperbarui: integrasi shell, hapus batas 35, CTA Jelajahi/Compare
│   ├── explore.dart                 # Baru: halaman Explore & modal _FilterSheet
│   ├── library.dart                 # Baru: segmen Favorit & Riwayat, pencarian & recovery
│   ├── detail.dart                  # Diperbarui: validasi ID, Website, Game Serupa, Riwayat, Compare
│   ├── compare.dart                 # Baru: tampilan 2 slot & ringkasan selisih jujur
│   └── game_picker.dart             # Baru: halaman pemilih /compare/select anti-duplikasi
└── widgets/
    ├── common.dart                  # Baru: GameArtwork, GameSearch, PageMessage, GameCard
    ├── favorite_button.dart         # Baru: tombol favorit sinkron dengan Feedback SnackBar
    └── compare_button.dart          # Baru: tombol Compare + dialog penggantian saat slot penuh

test/
├── fixtures.dart & memory_store.dart # Baru: mock HTTP & fake SnapshotStore deterministik
├── api_test.dart                    # Baru: uji API service, timeout, JSON cacat, validasi model
├── widget_test.dart                 # Diperbarui: uji katalog >35, search/filter Home, validasi Detail
├── library_test.dart                # Baru: uji persistensi UTC, antrean tulis, offline, layar sempit
├── explore_test.dart                # Baru: uji discovery, filter sheet, state independen
├── p1_convenience_test.dart         # Baru: uji Riwayat, Game Serupa, validasi URL, layar sempit P1
└── comparison_test.dart             # Baru: uji parser kapasitas/tanggal, stale token, UI Compare
```

#### Daftar Package yang Digunakan

| Package | Kategori | Fungsi dan Alasan Penggunaan |
|---|---|---|
| `material_ui` (`^1.13.0`) | Inti UI (UAS) | Menyediakan komponen Material 3 dan `NavigationBar` yang kompatibel dengan SDK Flutter 3.50.3 tanpa peringatan *deprecation* impor Material. |
| `http` (`^1.1.0`) | Jaringan (UTS) | Menjalankan permintaan HTTPS ke FreeToGame REST API dengan dukungan `http.Client` yang dapat diinjeksi untuk pengujian deterministik menggunakan `MockClient`. |
| `json_annotation` (`^4.12.0`), `json_serializable` (`^6.7.1`), `build_runner` (`^2.4.8`) | Serialisasi (UTS) | Menghasilkan kode konversi JSON untuk `DetailGame`, `MinimumSystemRequirements`, dan `Screenshot` secara otomatis dan konsisten. |
| `readmore` (`^2.2.0`) | UI Detail (UTS) | Menyediakan fitur ringkas dan perluas (*expand/collapse*) teks deskripsi panjang pada halaman Detail Game. |
| `shared_preferences` (`^2.5.6`) | Penyimpanan Lokal (UAS P0/P1) | Menyimpan snapshot JSON berversi untuk **Favorit** (`nexusgame.library.v1`) dan **Riwayat** (`nexusgame.history.v1`) melalui `SharedPreferencesAsync` agar bertahan saat *offline* maupun setelah restart. |
| `url_launcher` (`^6.3.3`) | Eksternal Browser (UAS P1) | Membuka URL website game tervalidasi ke browser eksternal (`LaunchMode.externalApplication`) dengan deklarasi `<queries>` HTTP/HTTPS di `AndroidManifest.xml`. |
| `flutter_test` & `flutter_lints` | Pengujian & Kualitas | Menjalankan 27 pengujian otomatis (unit & widget test) secara deterministik serta menegakkan analisis statis Dart/Flutter. |

---

### 2.2 Desain Antarmuka Pengguna (User Interface)

Antarmuka aplikasi mempertahankan identitas visual **Obsidian Gaming Dark** berbasis Material 3 dengan token warna terpusat pada `lib/core/app_theme.dart`: latar utama `#0F0F23`, permukaan kartu `#1E1C35`, permukaan tinggi/navigasi `#27273B`, warna utama `#7C3AED`, warna sekunder `#A78BFA`, dan teks utama `#F8FAFC`.

Navigasi utama dikelola oleh `MainShell` (`lib/view/main_shell.dart`) menggunakan `IndexedStack` dan Material 3 `NavigationBar` dengan empat destinasi tetap: **Home**, **Explore**, **Library**, dan **Compare**. Rute pendukung `/detail` dan `/compare/select` didorong (*push*) di atas *shell* yang sama sehingga posisi tab, teks pencarian, filter aktif, dan pilihan perbandingan tetap terjaga saat pengguna menekan tombol kembali. Pada Android, tombol kembali sistem pada tab selain *Home* diarahkan kembali ke tab *Home* melalui `PopScope`.

Berikut adalah dokumentasi antarmuka aktual hasil eksekusi pada emulator Android 17 (`Medium_Phone_API_37.0`, API 37):

<figure>
  <img src="screenshots/baseline-uts-android.png" alt="Tampilan Home versi UTS sebelum pengembangan UAS" />
  <figcaption><strong>Gambar 1. Tampilan Awal (Baseline UTS).</strong> Halaman Home versi UTS sebelum pengembangan UAS, belum memiliki navigasi multi-halaman, tombol favorit/perbandingan, dan masih memiliki ikon filter nonfungsional.</figcaption>
</figure>

<figure>
  <img src="screenshots/01-home-android.png" alt="Halaman Home NexusGame Store 2.0 dengan 4 tab navigasi" />
  <figcaption><strong>Gambar 2. Halaman Home Final (4-Tab).</strong> Menampilkan header NexusGame Store, kolom pencarian, CTA <em>Jelajahi</em>, chip filter genre lokal, carousel <em>Game Unggulan</em>, katalog lengkap 419 hasil, tombol Bandingkan &amp; Favorit, serta <em>NavigationBar</em> 4 destinasi.</figcaption>
</figure>

<figure>
  <img src="screenshots/00-library-kosong-android.png" alt="Halaman Library saat koleksi favorit masih kosong" />
  <figcaption><strong>Gambar 3. Halaman Library Kondisi Kosong.</strong> Menampilkan segmen Favorit/Riwayat, penghitung 0 game tersimpan, pesan informatif, dan tombol aksi <em>Jelajahi Game</em> menuju halaman Explore.</figcaption>
</figure>

<figure>
  <img src="screenshots/03-library-android.png" alt="Halaman Library berisi daftar game favorit tersimpan" />
  <figcaption><strong>Gambar 4. Halaman Library (Segmen Favorit).</strong> Menampilkan daftar game tersimpan secara persisten dengan pencarian koleksi, thumbnail, metadata genre/platform, serta tombol Bandingkan dan hapus Favorit.</figcaption>
</figure>

<figure>
  <img src="screenshots/06-explore-android.png" alt="Halaman Explore dengan filter genre dinamis dan pengurutan" />
  <figcaption><strong>Gambar 5. Halaman Explore (Discovery Independen).</strong> Menampilkan kolom pencarian terpisah dari Home, tombol panel filter, daftar chip genre dinamis dari katalog, indikator platform/urutan aktif, dan jumlah hasil.</figcaption>
</figure>

<figure>
  <img src="screenshots/06b-explore-filter-android.png" alt="Modal bottom sheet Filter Explore untuk Genre, Platform, dan Urutkan" />
  <figcaption><strong>Gambar 6. Panel Filter Explore (Bottom Sheet).</strong> Menyediakan pilihan Genre, Platform (Semua, PC, Browser), dan Urutkan dengan tombol <em>Reset</em>, <em>Terapkan</em>, dan ikon batal (<em>X</em>).</figcaption>
</figure>

<figure>
  <img src="screenshots/07-riwayat-android.png" alt="Segmen Riwayat pada halaman Library" />
  <figcaption><strong>Gambar 7. Segmen Riwayat pada Library.</strong> Mencatat game yang berhasil dibuka di Detail beserta waktu kunjungan lokal, pencarian riwayat, tombol <em>Hapus semua</em> terkonfirmasi, dan hapus satuan.</figcaption>
</figure>

<figure>
  <img src="screenshots/02-detail-android.png" alt="Bagian atas halaman Detail Game Overwatch" />
  <figcaption><strong>Gambar 8. Halaman Detail Game (Metadata, Website, Bandingkan &amp; Spesifikasi).</strong> Menampilkan artwork 16:9, badge genre/platform/status, pengembang/penerbit/rilis, tombol <em>Website game</em> dengan domain tujuan, tombol <em>Tambah ke perbandingan</em>, deskripsi <em>ReadMore</em>, dan spesifikasi minimum.</figcaption>
</figure>

<figure>
  <img src="screenshots/08-detail-p1-android.png" alt="Bagian bawah halaman Detail Game menampilkan Tangkapan layar dan Game Serupa" />
  <figcaption><strong>Gambar 9. Halaman Detail Game (Tangkapan Layar &amp; Game Serupa).</strong> Menampilkan galeri tangkapan layar horizontal dan hingga enam rekomendasi <em>Game Serupa</em> dari katalog bersama dengan tombol Bandingkan dan Favorit sinkron.</figcaption>
</figure>

<figure>
  <img src="screenshots/10-game-picker-android.png" alt="Halaman Game Picker untuk memilih Slot B perbandingan" />
  <figcaption><strong>Gambar 10. Halaman Game Picker (<code>/compare/select</code>).</strong> Menampilkan daftar katalog dengan pencarian, status nonaktif (<em>Sudah dipilih di slot lain</em>) untuk game pada Slot A, serta tombol <code>+</code> aktif untuk memilih game ke Slot B.</figcaption>
</figure>

<figure>
  <img src="screenshots/09-compare-android.png" alt="Halaman Bandingkan Game Overwatch dan PUBG Battlegrounds" />
  <figcaption><strong>Gambar 11. Halaman Bandingkan Game (Compare).</strong> Menampilkan Slot A dan Slot B sejajar beserta perhitungan selisih RAM minimum (<em>Overwatch membutuhkan 2 GB lebih sedikit</em>), Storage minimum (<em>PUBG membutuhkan 10 GB lebih sedikit</em>), dan selisih tanggal rilis (<em>265 hari</em>).</figcaption>
</figure>

<figure>
  <img src="screenshots/04-detail-offline-android.png" alt="Tampilan error jaringan dan tombol Coba lagi pada halaman Detail saat offline" />
  <figcaption><strong>Gambar 12. Penanganan Kondisi Offline pada Detail Game.</strong> Saat jaringan dinonaktifkan dan pengguna membuka item dari Library offline, Detail menampilkan pesan error jaringan berbahasa Indonesia, tombol <em>Coba lagi</em>, dan tombol <em>Kembali</em> yang tetap berfungsi.</figcaption>
</figure>

<figure>
  <img src="screenshots/05-library-layar-sempit-android.png" alt="Tampilan Library pada layar sempit 320 dp dengan skala teks 1,5x" />
  <figcaption><strong>Gambar 13. Uji Responsif Layar Sempit (320 dp, Skala Teks 1,5×).</strong> Tampilan Library dan bilah navigasi 4 tab tetap terbaca utuh tanpa terjadi <em>overflow</em> maupun pemotongan teks yang mengganggu.</figcaption>
</figure>

---

### 2.3 Implementasi dan Integrasi Fitur Baru

#### 1. Integrasi Shell Navigasi dan Named Routes (`lib/main.dart`, `lib/view/main_shell.dart`)

Seluruh *ViewModel* (`CatalogViewModel`, `LibraryViewModel` untuk favorit dan riwayat, serta `ComparisonViewModel`) diinisialisasi satu kali di `_MyAppState` dan dibagikan ke seluruh halaman melalui konstruktor. Rute `/detail` memvalidasi argumen bertipe `int` sehingga ID yang hilang atau tidak valid tidak lagi memicu pemuatan game *fallback* `540`.

```dart
// lib/view/main_shell.dart
child: Scaffold(
  body: IndexedStack(
    index: MainTab.values.indexOf(tab),
    children: [
      Home(
        catalog: widget.catalog,
        library: widget.library,
        compare: widget.compare,
        onExplore: () => _select(MainTab.explore),
        onOpenCompare: widget.onOpenCompare,
      ),
      ExplorePage(
        catalog: widget.catalog,
        library: widget.library,
        compare: widget.compare,
        onOpenCompare: widget.onOpenCompare,
      ),
      LibraryPage(
        library: widget.library,
        history: widget.history,
        compare: widget.compare,
        onBrowse: () => _select(MainTab.explore),
        onOpenCompare: widget.onOpenCompare,
      ),
      ComparePage(compare: widget.compare),
    ],
  ),
```

**Cara kerja:** Penggunaan `IndexedStack` menjaga *state* masing-masing tab (kata kunci pencarian *Home* dan *Explore*, chip filter terpilih, serta posisi *scroll*) agar tidak hilang saat pengguna berpindah tab atau kembali dari `/detail` dan `/compare/select`.

#### 2. Pengambilan Data Asinkron dan Validasi API (`lib/viewmodel/fetchgame.dart`)

`GameApiService` membungkus `http.Client` yang dapat diinjeksi saat pengujian, menerapkan *timeout* 15 detik, memeriksa status HTTP 200, menyaring item katalog yang cacat tanpa menggagalkan seluruh daftar, dan memastikan `id` pada respons detail cocok dengan `id` permintaan.

```dart
// lib/viewmodel/fetchgame.dart
Future<DetailGame> fetchDetail(int id) async {
  if (id <= 0) throw const GameApiException('ID game tidak valid.');
  final data = await _get('game', {'id': id.toString()});
  if (data is! Map<String, dynamic> || data['id'] != id) throw _badData;
  try {
    return DetailGame.fromJson(data);
  } on FormatException {
    throw _badData;
  }
}
```

**Cara kerja:** Kesalahan jaringan, *timeout*, HTTP non-200, maupun JSON tidak valid diklasifikasikan menjadi `GameApiException` dengan pesan berbahasa Indonesia yang ramah pengguna tanpa menampilkan *stack trace* ke UI.

#### 3. Persistensi Lokal Favorit & Riwayat (`lib/viewmodel/library_viewmodel.dart`)

`LibraryViewModel` digunakan kembali untuk dua koleksi terpisah melalui `CollectionKind.favorites` (`nexusgame.library.v1`) dan `CollectionKind.history` (`nexusgame.history.v1`). Seluruh operasi tulis diserialisasi melalui antrean *Future* (`_writes`) untuk mencegah *race condition* atau *lost update* saat pengguna mengetuk cepat.

```dart
// lib/viewmodel/library_viewmodel.dart
Future<SaveResult> add(Game game) {
  if (game.id <= 0 || game.title.trim().isEmpty) {
    return Future.value(SaveResult.failed);
  }
  return _queue(() {
    final exists = isFavorite(game.id);
    if (exists && kind == CollectionKind.favorites) return null;
    final updated = [
      (game: game, time: _now().toUtc()),
      ..._entries.where((entry) => entry.game.id != game.id),
    ];
    return _limited(updated);
  });
}
```

**Cara kerja:** Setiap entri disimpan sebagai snapshot ringkas `Game` + timestamp UTC ISO-8601 dan `schemaVersion: 1`. Pada mode `favorites`, penambahan ulang game yang sudah ada tidak mengubah urutan (`SaveResult.unchanged`), sedangkan pada mode `history`, game yang dibuka ulang dipindahkan ke posisi paling atas dan dipangkas maksimal 50 entri unik. Jika *storage* gagal menulis, state lama dipertahankan; jika JSON rusak, data asli tidak ditimpa diam-diam dan pengguna diberi opsi *Coba lagi* atau *Reset* terkonfirmasi.

#### 4. Filter Lanjutan, Rekomendasi Game Serupa & Validasi Website (`lib/util/discovery.dart`, `lib/service/url_opener.dart`)

Fungsi murni `discoverGames` menyaring salinan katalog dengan gabungan logika `AND` (query, genre, platform) dan pengurutan deterministik yang menempatkan tanggal tidak valid atau kosong di bagian akhir. Fungsi `similarGames` memilih hingga 6 game satu genre yang memiliki irisan platform terlebih dahulu tanpa memanggil API detail tambahan.

```dart
// lib/util/discovery.dart
List<Game> similarGames(Game active, List<Game> catalog) {
  if (active.genre.trim().isEmpty) return const [];
  final platforms = gamePlatforms(active.platform)
    ..remove(PlatformFilter.other);
  final ids = {active.id};
  final candidates = catalog.where((game) {
    return game.id > 0 &&
        game.title.trim().isNotEmpty &&
        _sameGenre(game, active.genre) &&
        ids.add(game.id);
  }).toList();
  bool overlaps(Game game) =>
      gamePlatforms(game.platform).any(platforms.contains);
  candidates.sort((a, b) {
    final platformOrder = (overlaps(b) ? 1 : 0) - (overlaps(a) ? 1 : 0);
    if (platformOrder != 0) return platformOrder;
    final dates = _dates(a, b, latestFirst: true);
    return dates == 0 ? _identity(a, b) : dates;
  });
  return candidates.take(6).toList();
}
```

Untuk pembukaan website game di `Detail`, fungsi `validGameWebsite` memeriksa bahwa URL hanya memakai skema `http` atau `https`, memiliki *authority* dan *host* valid, serta bebas dari spasi atau *userinfo* sebelum diteruskan ke `launchUrl(..., mode: LaunchMode.externalApplication)`.

#### 5. Perbandingan Spesifikasi dan Proteksi Respons Stale (`lib/viewmodel/comparison_viewmodel.dart`, `lib/util/comparison_parser.dart`)

`ComparisonViewModel` mengelola *Slot A* dan *Slot B* dengan penolakan ID duplikat serta token `generation` per slot agar respons jaringan yang terlambat (*stale*) dari pilihan sebelumnya tidak menimpa pilihan baru.

```dart
// lib/util/comparison_parser.dart
CapacityValue parseCapacity(String? raw, CapacityKind kind) {
  final source = raw ?? '';
  final trimmed = source.trim();
  if (_missingTokens.contains(trimmed.toLowerCase())) {
    return CapacityValue(status: ParseStatus.missing, raw: source);
  }
  final pattern = kind == CapacityKind.memory
      ? _memoryPattern
      : _storagePattern;
  final match = pattern.firstMatch(trimmed);
  if (match == null) {
    return CapacityValue(status: ParseStatus.unparseable, raw: source);
  }
  final number = double.tryParse(match[1]!);
  if (number == null || !number.isFinite || number <= 0) {
    return CapacityValue(status: ParseStatus.unparseable, raw: source);
  }
  // Konversi desimal: 1 GB = 1.000 MB, 1 TB = 1.000.000 MB
  final unit = match[2]!.toUpperCase();
  final multiplier = switch (unit) {
    'MB' => 1.0,
    'GB' => 1000.0,
    'TB' => 1000000.0,
    _ => 0.0,
  };
  ...
```

**Cara kerja:** `parseCapacity` hanya menerima satu angka positif dengan satuan `MB`/`GB`/`TB` (konvensi desimal) dan sufiks standar. Nilai rentang atau ambigu (mis. `4 GB / 8 GB RAM`, `8 GiB`, `20–40 GB`) ditandai sebagai `unparseable` dan tetap menampilkan teks asli dengan ringkasan *"Tidak dapat dibandingkan"* tanpa imputasi angka nol.

---

### 2.4 Pengujian Aplikasi

Pengujian dilakukan menggunakan dua pendekatan: (1) pemeriksaan statis serta 27 pengujian otomatis deterministik dengan `MockClient` dan `MemoryStore` (tanpa ketergantungan jaringan langsung), dan (2) pengujian manual langsung pada emulator **Android 17 (API 37, `Medium_Phone_API_37.0`)** dengan REST API FreeToGame nyata.

#### Ringkasan Pemeriksaan Teknis Akhir

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Format Kode | `dart format --output=none --set-exit-if-changed lib test` | **PASS** — 31 file terformat rapi (0 perubahan) |
| Analisis Statis | `flutter analyze --no-pub` | **PASS** — 0 *issues* |
| Automated Test | `flutter test --no-pub` | **PASS** — 27/27 kasus uji lulus |
| Build Android APK | `flutter build apk --debug --no-pub` | **PASS** — `build/app/outputs/flutter-apk/app-debug.apk` |

#### Tabel Pengujian Otomatis (`flutter test`)

| Kode Uji | Berkas Uji | Cakupan Skenario | Hasil |
|---|---|---|---|
| T01, T02, T04 | `test/api_test.dart` | Validasi katalog (lewati item cacat), *timeout* 15 dtk, HTTP non-200, JSON rusak, detail parsial & galeri valid | **PASS** (3/3) |
| T01–T05 | `test/widget_test.dart` | Katalog >35 item (44 game), pencarian *case-insensitive* + filter genre lokal, error/retry, validasi ID `/detail` | **PASS** (3/3) |
| T06–T09, T15, T16, T25 | `test/library_test.dart` | Antrean tulis serial, dedup favorit, *snapshot* rusak & reset eksplisit, sinkronisasi lintas tab, mode offline, layar 320 dp skala 1,8× | **PASS** (5/5) |
| T17, T22 | `test/explore_test.dart` | Kategori genre dinamis, filter platform gabungan, sort deterministik (tanggal invalid di akhir), *cancel/apply/reset* filter, state terpisah dari Home | **PASS** (2/2) |
| T18–T21, T23 | `test/p1_convenience_test.dart` | Riwayat unik maks 50, hapus satuan/semua terkonfirmasi tanpa ubah favorit, *Game Serupa* maks 6 tanpa extra fetch, validator URL ketat, layar sempit P1 | **PASS** (8/8) |
| T10–T14, T24, T25 | `test/comparison_test.dart` | Parser kapasitas & tanggal kalender ISO *leap year*, tolak duplikat slot, proteksi respons *stale*, dialog slot penuh, retry parsial, tombol `+` pada `GamePickerPage`, UI 2 kolom 320 dp | **PASS** (6/6) |

#### Tabel Pengujian Manual Perangkat Android 17 (`Medium_Phone_API_37.0`)

| ID Uji | Skenario | Hasil yang Diharapkan | Hasil Aktual | Status |
|---|---|---|---|---|
| M-T01 | Katalog, cari & filter lokal Home | Seluruh game tampil (>35), chip genre menyaring di Home, Detail sesuai ID | Katalog live memuat **419 game**; chip *Menembak* menyaring lokal menjadi **105 hasil**; Detail terbuka akurat | **PASS** |
| M-T02 | Favorit dari Home & Detail | Koleksi Library sinkron dengan status favorit | Favorit *Overwatch* dari Detail dan *PUBG: BATTLEGROUNDS* dari Home tampil di Library (`2 game tersimpan`) | **PASS** |
| M-T03 | Persistensi lintas `force-stop` | Koleksi Favorit dan Riwayat bertahan setelah aplikasi dimatikan paksa | Setelah `am force-stop` dan dibuka ulang, Favorit dan Riwayat tetap tersimpan dengan timestamp lokal | **PASS** |
| M-T04 | Mode *offline* & pemulihan | Library tetap tampil; Detail offline menampilkan error, *Coba lagi*, dan *Kembali* | Dengan Wi-Fi & data nonaktif, Library menampilkan *Overwatch*; Detail tampil pesan jaringan + pulih saat online + *Coba lagi* | **PASS** |
| M-T05 – M-T08 | Compare 2 game, Picker & tombol `+` | Picker mengecualikan slot lain, tombol `+` memilih game, selisih RAM/storage/rilis akurat | *Overwatch* di Slot A terkunci di Picker (*Sudah dipilih di slot lain*); ketuk tombol `+` pada *PUBG* mengisi Slot B dan menampilkan selisih RAM 2 GB, Storage 10 GB, rilis 265 hari | **PASS** |
| M-T09, M-T14 | Layar sempit 320 dp skala teks 1,5× | Tidak ada *overflow*, seluruh teks dan 4 tab tetap terbaca | Tampilan Library dan Detail dapat digulir dan dibaca penuh tanpa *overflow* | **PASS** |
| M-T10 – M-T13 | Explore filter/sort, Riwayat, Game Serupa, Website | Explore filter bekerja, Riwayat tercatat, Game Serupa relevan, Website membuka browser eksternal | Filter *Browser* + *Terbaru* menghasilkan 72 game; *Website game* (`www.freetogame.com`) membuka Chrome eksternal; *Game Serupa* tampil 6 kandidat | **PASS** |

---

## BAB III. PENUTUP

### 3.1 Kesimpulan

Pengembangan aplikasi **NexusGame Store 2.0** telah diselesaikan untuk seluruh cakupan wajib **P0** (penyempurnaan katalog penuh, validasi Detail, *MainShell* terintegrasi, dan *Personal Library* persisten), cakupan **P1** (*Explore* dengan filter/sorting independen, segmen *Riwayat* persisten maks 50 entri, rekomendasi *Game Serupa*, serta akses *Website game* tervalidasi), dan cakupan **P2** (*Game Comparison* dua slot dan *Game Picker* dengan parser kapasitas/tanggal konservatif).

Seluruh verifikasi teknis — `dart format`, `flutter analyze` (0 issues), 27 pengujian otomatis `flutter test` (27/27 lulus), build APK debug, serta pengujian manual langsung pada emulator Android 17 dengan 419 data live dari FreeToGame REST API — berjalan baik dan sesuai dengan rancangan integrasi antarhalaman.

### 3.2 Saran

1. Menambahkan mekanisme *in-memory cache* sementara untuk respons endpoint `/game?id={id}` selama sesi aktif agar pengguna yang bolak-balik membuka Detail dan Compare tidak melakukan permintaan jaringan berulang untuk ID yang sama.
2. Menyempurnakan konsistensi kontras komponen sekunder (seperti `SnackBar` dan `OutlinedButton` pada `app_theme.dart`) serta menguji langsung di berbagai perangkat Android fisik dengan ukuran layar dan rasio aspek yang beragam.

---

## DAFTAR PUSTAKA

- Flutter Team. *Flutter Documentation*. Tersedia di: https://docs.flutter.dev/
- Dart Team. *Dart Language Documentation*. Tersedia di: https://dart.dev/guides
- Flutter Community. *material_ui Package*. Tersedia di: https://pub.dev/packages/material_ui
- Flutter Team. *shared_preferences Package*. Tersedia di: https://pub.dev/packages/shared_preferences
- Flutter Team. *url_launcher Package*. Tersedia di: https://pub.dev/packages/url_launcher
- Dart Team. *http Package*. Tersedia di: https://pub.dev/packages/http
- Google Dart Team. *json_serializable & json_annotation Packages*. Tersedia di: https://pub.dev/packages/json_serializable
- Readmore Contributors. *readmore Package*. Tersedia di: https://pub.dev/packages/readmore
- FreeToGame. *Free-To-Play Games Database REST API Documentation*. Tersedia di: https://www.freetogame.com/api-doc
- Majid, Muhammad Nailul Ghufron. *Repository Source Code NexusGame Store 2.0 (UAS Pemrograman Mobile)*. Tersedia di: https://github.com/nailulgh/UAS_Pemrograman_Mobile_NexusGame_2.0.0
