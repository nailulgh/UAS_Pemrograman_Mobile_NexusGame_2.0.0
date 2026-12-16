import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:uts_teori_game_app/main.dart';
import 'package:uts_teori_game_app/model/game.dart';
import 'package:uts_teori_game_app/util/comparison_parser.dart';
import 'package:uts_teori_game_app/util/discovery.dart';
import 'package:uts_teori_game_app/viewmodel/comparison_viewmodel.dart';

import 'fixtures.dart';
import 'memory_store.dart';

Map<String, Object?> _detailPayload(
  int id, {
  String? title,
  String genre = 'Shooter',
  String platform = 'PC (Windows)',
  String releaseDate = '2022-10-04',
  String status = 'Live',
  String? os = 'Windows 10',
  String? processor = 'Intel Core i3',
  String? memory = '6 GB RAM',
  String? graphics = 'GTX 660',
  String? storage = '50 GB available space',
  bool includeRequirements = true,
}) => {
  'id': id,
  'title': title ?? 'Game $id',
  'thumbnail': 'https://example.com/$id.jpg',
  'status': status,
  'short_description': 'Short $id',
  'description': 'Desc $id',
  'game_url': 'https://example.com/$id',
  'genre': genre,
  'platform': platform,
  'publisher': 'Pub $id',
  'developer': 'Dev $id',
  'release_date': releaseDate,
  'freetogame_profile_url': 'https://freetogame.com/$id',
  if (includeRequirements)
    'minimum_system_requirements': {
      'os': os,
      'processor': processor,
      'memory': memory,
      'graphics': graphics,
      'storage': storage,
    },
  'screenshots': const [],
};

void main() {
  test(
    'T12 parser kapasitas RAM dan storage semua contoh §7.2 dan selisih',
    () {
      final ram6 = parseCapacity('6 GB RAM', CapacityKind.memory);
      expect(ram6.status, ParseStatus.valid);
      expect(ram6.megabytes, 6000);

      final ram8 = parseCapacity('8GB', CapacityKind.memory);
      expect(ram8.status, ParseStatus.valid);
      expect(ram8.megabytes, 8000);

      final ram512 = parseCapacity('512 MB', CapacityKind.memory);
      expect(ram512.status, ParseStatus.valid);
      expect(ram512.megabytes, 512);

      final ram15 = parseCapacity('1.5 GB', CapacityKind.memory);
      expect(ram15.status, ParseStatus.valid);
      expect(ram15.megabytes, 1500);

      final st50 = parseCapacity('50 GB available space', CapacityKind.storage);
      expect(st50.status, ParseStatus.valid);
      expect(st50.megabytes, 50000);

      final st1tb = parseCapacity('1 TB SSD', CapacityKind.storage);
      expect(st1tb.status, ParseStatus.valid);
      expect(st1tb.megabytes, 1000000);

      for (final unparseable in [
        '4 GB / 8 GB RAM',
        'At least 8 GB (16 recommended)',
        '8 GiB',
        '0 GB',
        '-2 GB',
      ]) {
        expect(
          parseCapacity(unparseable, CapacityKind.memory).status,
          ParseStatus.unparseable,
        );
      }
      expect(
        parseCapacity('20–40 GB', CapacityKind.storage).status,
        ParseStatus.unparseable,
      );

      for (final missing in [null, '', 'N/A', '-']) {
        expect(
          parseCapacity(missing, CapacityKind.memory).status,
          ParseStatus.missing,
        );
      }

      // Selisih sama unit
      final diffRam = compareCapacities(ram6, ram8, 'Game A', 'Game B');
      expect(diffRam.direction, DiffDirection.firstLower);
      expect(diffRam.summary, 'Game A membutuhkan 2 GB lebih sedikit');

      // Setara lintas unit
      final diffEqual = compareCapacities(
        parseCapacity('1000 MB', CapacityKind.memory),
        parseCapacity('1 GB', CapacityKind.memory),
        'Game A',
        'Game B',
      );
      expect(diffEqual.direction, DiffDirection.equal);
      expect(diffEqual.crossUnit, isTrue);
      expect(diffEqual.summary, 'Setara (perkiraan berdasarkan data API)');

      final diffSameUnitEqual = compareCapacities(
        parseCapacity('1 GB', CapacityKind.memory),
        parseCapacity('1 GB', CapacityKind.memory),
        'Game A',
        'Game B',
      );
      expect(diffSameUnitEqual.direction, DiffDirection.equal);
      expect(diffSameUnitEqual.crossUnit, isFalse);
      expect(diffSameUnitEqual.summary, 'Setara');

      // Lintas unit berbeda menyertakan label perkiraan berdasarkan data API
      final diffCross = compareCapacities(ram512, ram15, 'Game A', 'Game B');
      expect(diffCross.crossUnit, isTrue);
      expect(
        diffCross.summary,
        'Game A membutuhkan 988 MB lebih sedikit (perkiraan berdasarkan data API)',
      );

      // Selisih sangat kecil (< 1 MB) tidak dibulatkan menjadi 0
      final diffTiny = compareCapacities(
        parseCapacity('1.2 MB', CapacityKind.memory),
        parseCapacity('1.5 MB', CapacityKind.memory),
        'Game A',
        'Game B',
      );
      expect(diffTiny.direction, DiffDirection.firstLower);
      expect(
        diffTiny.summary,
        'Game A membutuhkan kurang dari 1 MB lebih sedikit',
      );

      // Data ambigu -> Tidak dapat dibandingkan
      final diffBad = compareCapacities(
        ram6,
        parseCapacity('4 GB / 8 GB RAM', CapacityKind.memory),
        'Game A',
        'Game B',
      );
      expect(diffBad.direction, DiffDirection.incomparable);
      expect(diffBad.summary, 'Tidak dapat dibandingkan');
    },
  );

  test(
    'T13 tanggal rilis kalender ISO valid, invalid, leap year, dan setara',
    () {
      final leap = compareReleaseDates(
        '2024-02-29',
        '2024-02-28',
        'Leap Game',
        'Prev Game',
      );
      expect(leap.daysDifference, 1);
      expect(leap.summary, 'Leap Game dirilis lebih baru (1 hari)');

      final invalid = compareReleaseDates(
        '2023-02-29',
        '2024-02-28',
        'Invalid',
        'Valid',
      );
      expect(invalid.daysDifference, isNull);
      expect(invalid.summary, 'Tidak dapat dibandingkan');

      final equal = compareReleaseDates('2025-05-10', '2025-05-10', 'A', 'B');
      expect(equal.daysDifference, 0);
      expect(equal.summary, 'Tanggal rilis sama');
    },
  );

  test('T10/T11/T14 ComparisonViewModel cegah duplikat, kelola gagal parsial, dan abaikan respons stale', () async {
    final completers = <int, Completer<http.Response>>{};
    var failId = -1;
    final api = mockApi((request) {
      final id = int.parse(request.url.queryParameters['id']!);
      if (failId == id) return http.Response('fail', 500);
      final c = Completer<http.Response>();
      completers[id] = c;
      return c.future;
    });

    final vm = ComparisonViewModel(api);
    addTearDown(vm.dispose);

    const g1 = Game(id: 1, title: 'One');
    const g2 = Game(id: 2, title: 'Two');
    const g3 = Game(id: 3, title: 'Three');

    expect(vm.tryAdd(g1), AddCompareStatus.addedToA);
    expect(vm.tryAdd(g1), AddCompareStatus.alreadySelected);
    expect(vm.tryAdd(g2), AddCompareStatus.addedToB);
    expect(vm.tryAdd(g3), AddCompareStatus.slotsFull);
    await pumpEventQueue();

    // Duplikat ke slot B ditolak
    vm.selectSlot(1, g1);
    expect(vm.slotB.summary?.id, 2);

    // Uji ganti Slot B dari g2 ke g3 sementara g2 masih berjalan (stale response)
    vm.selectSlot(1, g3);
    await pumpEventQueue();
    completers[2]!.complete(jsonResponse(_detailPayload(2, title: 'Old Two')));
    await pumpEventQueue();
    expect(vm.slotB.summary?.id, 3);
    expect(vm.slotB.detail, isNull);
    expect(vm.slotB.loading, isTrue);

    // Selesaikan g1 dan g3
    completers[1]!.complete(jsonResponse(_detailPayload(1, title: 'One')));
    completers[3]!.complete(jsonResponse(_detailPayload(3, title: 'Three')));
    await pumpEventQueue();
    expect(vm.bothReady, isTrue);

    // Reset saat loading membatalkan pengisian slot oleh request lama
    vm.selectSlot(0, g2);
    await pumpEventQueue();
    vm.reset();
    completers[2]!.complete(jsonResponse(_detailPayload(2, title: 'Late Two')));
    await pumpEventQueue();
    expect(vm.slotA.hasSelection, isFalse);
    expect(vm.slotB.hasSelection, isFalse);

    // Satu slot gagal, slot lain tetap sehat dan retry memulihkan
    failId = 2;
    vm.selectSlot(0, g1);
    vm.selectSlot(1, g2);
    await pumpEventQueue();
    completers[1]!.complete(jsonResponse(_detailPayload(1, title: 'One')));
    await pumpEventQueue();
    expect(vm.slotA.hasValidDetail, isTrue);
    expect(vm.slotB.error, isNotNull);

    failId = -1;
    vm.retrySlot(1);
    await pumpEventQueue();
    completers[2]!.complete(jsonResponse(_detailPayload(2, title: 'Two')));
    await pumpEventQueue();
    expect(vm.bothReady, isTrue);
  });

  testWidgets(
    'T10/T24/T25 tambah dari Home/Detail, Picker kecualikan duplikat/batal, tabel compare dan layar sempit',
    (tester) async {
      tester.view.physicalSize = const Size(320, 620);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final api = mockApi((request) {
        if (request.url.path.endsWith('/games')) {
          return jsonResponse([
            gameJson(1, title: 'Apex Alpha'),
            gameJson(2, title: 'Beta Strike'),
            gameJson(3, title: 'Gamma Quest'),
          ]);
        }
        final id = int.parse(request.url.queryParameters['id']!);
        return jsonResponse(
          id == 1
              ? _detailPayload(
                  1,
                  title: 'Apex Alpha',
                  memory: '6 GB RAM',
                  storage: '50 GB available space',
                  releaseDate: '2022-10-04',
                  processor:
                      'Very Long CPU Name Without Ranking For Small Screen',
                )
              : id == 2
              ? _detailPayload(
                  2,
                  title: 'Beta Strike',
                  memory: '8 GB RAM',
                  storage: '80 GB',
                  releaseDate: '2024-10-04',
                  processor: 'Intel Core i5',
                )
              : _detailPayload(
                  3,
                  title: 'Gamma Quest',
                  memory: '4 GB / 8 GB RAM',
                  storage: 'N/A',
                ),
        );
      });

      await tester.pumpWidget(MyApp(api: api, store: MemoryStore()));
      await tester.pumpAndSettle();

      // 4 destinasi NavigationBar aktif pada P2
      expect(find.byType(NavigationDestination), findsNWidgets(4));

      // Tambah Game 1 ke perbandingan dari Home
      final homeScroll = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.dragUntilVisible(
        find.byTooltip('Tambahkan ke perbandingan'),
        homeScroll,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambahkan ke perbandingan').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Ditambahkan ke perbandingan (Slot A).'),
        findsOneWidget,
      );

      // Buka tab Compare via aksi SnackBar 'Lihat perbandingan'
      await tester.tap(find.text('Lihat perbandingan'));
      await tester.pumpAndSettle();
      expect(find.text('Bandingkan Game'), findsOneWidget);
      expect(
        find.text('Pilih satu game lagi untuk melihat perbandingan.'),
        findsOneWidget,
      );

      // Buka Game Picker dari Slot B -> verifikasi Game 1 dikecualikan, batal tidak mengubah
      await tester.tap(find.text('Pilih Game'));
      await tester.pumpAndSettle();
      expect(find.text('Sudah dipilih di slot lain'), findsOneWidget);
      await tester.tap(find.text('Apex Alpha'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Slot B'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        find.text('Pilih satu game lagi untuk melihat perbandingan.'),
        findsOneWidget,
      );

      // Pilih Game 2 (Beta Strike) melalui tombol + pada Game Picker
      await tester.tap(find.text('Pilih Game'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Pilih Beta Strike'));
      await tester.pumpAndSettle();

      // Verifikasi hasil perbandingan RAM, Storage, Tanggal rilis, teks CPU tanpa ranking & disclaimer
      await tester.scrollUntilVisible(
        find.text('Apex Alpha membutuhkan 2 GB lebih sedikit'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Apex Alpha membutuhkan 2 GB lebih sedikit'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Apex Alpha membutuhkan 30 GB lebih sedikit'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Apex Alpha membutuhkan 30 GB lebih sedikit'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Beta Strike dirilis lebih baru (731 hari)'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Beta Strike dirilis lebih baru (731 hari)'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('bukan pengujian performa'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('bukan pengujian performa'), findsOneWidget);

      // Buka Detail dari Slot A lalu kembali mempertahankan state Compare
      await tester.dragUntilVisible(
        find.text('Apex Alpha'),
        find.byType(Scrollable).first,
        const Offset(0, 150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apex Alpha'));
      await tester.pumpAndSettle();
      expect(find.text('Sudah di perbandingan'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Bandingkan Game'), findsOneWidget);

      // Reset menghapus kedua slot
      await tester.ensureVisible(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Pilih dua game untuk membandingkan metadata dan spesifikasi minimum.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'crossUnit equal shows API estimate note and parseReleaseDate trims spaces',
    () {
      final equalCross = compareCapacities(
        parseCapacity('1000 MB', CapacityKind.storage),
        parseCapacity('1 GB', CapacityKind.storage),
        'Game A',
        'Game B',
      );
      expect(equalCross.direction, DiffDirection.equal);
      expect(equalCross.crossUnit, isTrue);
      expect(equalCross.summary, 'Setara (perkiraan berdasarkan data API)');

      expect(parseReleaseDate(' 2024-02-29 '), DateTime.utc(2024, 2, 29));
      expect(parseReleaseDate('   '), isNull);
    },
  );

  testWidgets(
    'dialog slot penuh mengganti slot terpilih dan retry parsial memulihkan Slot B',
    (tester) async {
      var failSlotB = true;
      final api = mockApi((req) async {
        if (req.url.path.endsWith('/games')) {
          return jsonResponse([
            gameJson(1, title: 'Apex Alpha'),
            gameJson(2, title: 'Beta Strike'),
            gameJson(3, title: 'Gamma Quest'),
          ]);
        }
        final id = int.parse(req.url.queryParameters['id']!);
        if (id == 2 && failSlotB) {
          return http.Response('server error', 500);
        }
        return jsonResponse(
          id == 1
              ? _detailPayload(1, title: 'Apex Alpha', memory: '8 GB RAM')
              : id == 2
              ? _detailPayload(2, title: 'Beta Strike', memory: '6 GB RAM')
              : _detailPayload(3, title: 'Gamma Quest', memory: '4 GB RAM'),
        );
      });

      await tester.pumpWidget(MyApp(api: api, store: MemoryStore()));
      await tester.pumpAndSettle();

      // Scroll ke daftar katalog Home lalu isi Slot A & Slot B (Slot B gagal dulu)
      final homeScroll = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.drag(homeScroll, const Offset(0, -350));
      await tester.pumpAndSettle();

      final compareButtons = find.byTooltip('Tambahkan ke perbandingan');
      await tester.tap(compareButtons.at(0));
      await tester.pumpAndSettle();
      await tester.tap(compareButtons.at(1));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(find.text('Apex Alpha'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);

      // Retry parsial Slot B berhasil tanpa menghapus Slot A
      failSlotB = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(
        find.text('Beta Strike membutuhkan 2 GB lebih sedikit'),
        findsOneWidget,
      );

      // Kembali ke Home lalu ketuk Compare pada game ke-3 -> dialog slot penuh
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.text('Home'))).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambahkan ke perbandingan').last);
      await tester.pumpAndSettle();
      expect(find.text('Slot perbandingan penuh'), findsOneWidget);
      expect(find.text('Ganti Slot A (Apex Alpha)'), findsOneWidget);
      expect(find.text('Ganti Slot B (Beta Strike)'), findsOneWidget);

      await tester.tap(find.text('Ganti Slot B (Beta Strike)'));
      await tester.pumpAndSettle();
      expect(find.text('Gamma Quest mengisi Slot B.'), findsOneWidget);

      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(
        find.text('Gamma Quest membutuhkan 4 GB lebih sedikit'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
