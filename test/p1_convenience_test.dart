import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:uts_teori_game_app/main.dart';
import 'package:uts_teori_game_app/model/game.dart';
import 'package:uts_teori_game_app/service/url_opener.dart';
import 'package:uts_teori_game_app/util/discovery.dart';
import 'package:uts_teori_game_app/viewmodel/library_viewmodel.dart';

import 'fixtures.dart';
import 'memory_store.dart';

void main() {
  test('T18 riwayat unik, batas 50, urutan terbaru, dan persistensi', () async {
    final store = MemoryStore();
    var tick = 0;
    final history = LibraryViewModel(
      store,
      kind: CollectionKind.history,
      now: () => DateTime.utc(2026, 12, 16, 2, 0, tick++),
    );
    addTearDown(history.dispose);
    await history.restore();

    for (var id = 1; id <= 55; id++) {
      expect(
        await history.add(Game(id: id, title: 'Game $id')),
        SaveResult.changed,
      );
    }
    expect(history.entries, hasLength(50));
    expect(history.entries.first.game.id, 55);
    expect(history.entries.last.game.id, 6);

    // Membuka kembali game lama memindahkannya ke urutan teratas tanpa duplikasi
    expect(
      await history.add(const Game(id: 10, title: 'Game 10')),
      SaveResult.changed,
    );
    expect(history.entries, hasLength(50));
    expect(history.entries.first.game.id, 10);
    expect(history.entries.where((e) => e.game.id == 10), hasLength(1));

    // Pulih offline setelah restart
    final restarted = LibraryViewModel(store, kind: CollectionKind.history);
    addTearDown(restarted.dispose);
    await restarted.restore();
    expect(restarted.entries, hasLength(50));
    expect(restarted.entries.first.game.id, 10);
    expect(restarted.entries.every((e) => e.time.isUtc), isTrue);
  });

  testWidgets(
    'T18/T19 Detail mencatat kunjungan valid saja, Library-Riwayat cari/hapus/reset tanpa mengubah favorit',
    (tester) async {
      final store = MemoryStore()
        ..values[LibraryViewModel.key] = jsonEncode({
          'schemaVersion': 1,
          'favorites': [
            {
              'game': gameJson(99, title: 'Fav Tetap'),
              'addedAt': '2026-12-16T01:00:00Z',
            },
          ],
        });
      var failDetail = false;
      final api = mockApi((request) {
        if (request.url.path.endsWith('/games')) {
          return jsonResponse([
            gameJson(11, title: 'Alpha Shoot'),
            gameJson(12, title: 'Beta RPG', genre: 'MMORPG'),
          ]);
        }
        final id = int.parse(request.url.queryParameters['id']!);
        if (failDetail) return http.Response('error', 500);
        return jsonResponse(
          id == 11
              ? gameJson(11, title: 'Alpha Shoot')
              : gameJson(12, title: 'Beta RPG', genre: 'MMORPG'),
        );
      });

      await tester.pumpWidget(MyApp(api: api, store: store));
      await tester.pumpAndSettle();

      // Buka Detail valid pertama (11)
      await tester.tap(find.text('Alpha Shoot').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Buka Detail gagal -> tidak tercatat di riwayat
      failDetail = true;
      await tester.tap(find.text('Beta RPG').first);
      await tester.pumpAndSettle();
      expect(find.text('Coba lagi'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Buka Detail invalid ID -> tidak tercatat
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed('/detail', arguments: 0);
      await tester.pumpAndSettle();
      expect(find.text('ID game tidak valid.'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Buka Detail valid kedua (12)
      failDetail = false;
      await tester.tap(find.text('Beta RPG').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Cek Library -> Favorit & Riwayat independen
      await tester.tap(find.widgetWithText(NavigationDestination, 'Library'));
      await tester.pumpAndSettle();
      expect(find.text('1 game tersimpan'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Fav');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('2 game dilihat'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Beta RPG')).dy,
        lessThan(tester.getTopLeft(find.text('Alpha Shoot')).dy),
      );

      // Pencarian di riwayat independen dari pencarian favorit
      await tester.enterText(find.byType(TextField), 'Alpha');
      await tester.pumpAndSettle();
      expect(find.text('1 hasil pencarian'), findsOneWidget);

      // Hapus satu entri dari riwayat
      await tester.tap(find.byTooltip('Hapus dari riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('1 game dilihat'), findsOneWidget);

      // Hapus semua dengan dialog konfirmasi (batal lalu konfirmasi)
      await tester.tap(find.text('Hapus semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('1 game dilihat'), findsOneWidget);

      await tester.tap(find.text('Hapus semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus semua'));
      await tester.pumpAndSettle();
      expect(find.text('0 game dilihat'), findsOneWidget);
      expect(find.text('Belum ada game dilihat'), findsOneWidget);

      // Favorit tetap utuh dan search favorit tetap terjaga
      await tester.tap(find.widgetWithText(ChoiceChip, 'Favorit'));
      await tester.pumpAndSettle();
      expect(find.text('1 game tersimpan'), findsOneWidget);
      expect(find.text('Fav Tetap'), findsOneWidget);
    },
  );

  test('T19 riwayat korup dan gagal tulis tidak merusak favorit', () async {
    final store = MemoryStore()
      ..values[LibraryViewModel.key] = jsonEncode({
        'schemaVersion': 1,
        'favorites': [
          {
            'game': gameJson(1, title: 'Fav Aman'),
            'addedAt': '2026-12-16T01:00:00Z',
          },
        ],
      })
      ..values[CollectionKind.history.key] =
          '{"schemaVersion":99,"entries":[]}';

    final fav = LibraryViewModel(store, kind: CollectionKind.favorites);
    final hist = LibraryViewModel(store, kind: CollectionKind.history);
    addTearDown(fav.dispose);
    addTearDown(hist.dispose);

    await Future.wait([fav.restore(), hist.restore()]);
    expect(fav.state, RestoreState.ready);
    expect(fav.entries, hasLength(1));
    expect(hist.state, RestoreState.corrupt);

    expect(await hist.resetCorrupt(), SaveResult.changed);
    expect(hist.state, RestoreState.ready);
    expect(hist.entries, isEmpty);
    expect(fav.entries, hasLength(1));

    store.failWrites = true;
    expect(
      await hist.add(const Game(id: 2, title: 'Gagal')),
      SaveResult.failed,
    );
    expect(hist.entries, isEmpty);
    expect(fav.entries, hasLength(1));
  });

  test('T20 logika Game Serupa sesuai aturan §7.4', () {
    const active = Game(
      id: 100,
      title: 'Active Shooter',
      genre: 'Shooter',
      platform: 'PC (Windows), Web Browser',
    );
    final catalog = [
      active,
      const Game(
        id: 100,
        title: 'Duplikat Aktif',
        genre: 'Shooter',
        platform: 'PC',
      ),
      const Game(id: 0, title: 'Invalid ID', genre: 'Shooter', platform: 'PC'),
      const Game(
        id: 1,
        title: 'No Overlap Old',
        genre: 'shooter',
        platform: 'Console',
        releaseDate: '2025-01-01',
      ),
      const Game(
        id: 2,
        title: 'Match Old',
        genre: 'Shooter',
        platform: 'Web Browser',
        releaseDate: '2021-05-01',
      ),
      const Game(
        id: 3,
        title: 'Match New',
        genre: 'Shooter',
        platform: 'PC (Windows)',
        releaseDate: '2024-06-01',
      ),
      const Game(
        id: 3,
        title: 'Match New Dup',
        genre: 'Shooter',
        platform: 'PC (Windows)',
        releaseDate: '2024-06-01',
      ),
      const Game(
        id: 4,
        title: 'Match Invalid Date',
        genre: 'Shooter',
        platform: 'PC',
        releaseDate: '2023-02-29',
      ),
      const Game(
        id: 5,
        title: 'Beda Genre',
        genre: 'MMORPG',
        platform: 'PC',
        releaseDate: '2026-01-01',
      ),
      for (var id = 10; id <= 15; id++)
        Game(
          id: id,
          title: 'Extra $id',
          genre: 'Shooter',
          platform: 'PC',
          releaseDate: '2022-01-0$id',
        ),
    ];
    final result = similarGames(active, catalog);
    expect(result, hasLength(6));
    expect(result.any((g) => g.id == 100 || g.id == 0 || g.id == 5), isFalse);
    expect(result.map((g) => g.id).toSet(), hasLength(6));
    // Match New (id 3, 2024) di atas Extra (2022) & Match Old (2021); invalid date (id 4) di bawah tanggal valid
    expect(result.first.id, 3);
    expect(
      similarGames(const Game(id: 200, title: 'No Genre', genre: ''), catalog),
      isEmpty,
    );
  });

  testWidgets(
    'T20 Detail menampilkan Game Serupa tanpa extra fetch dan sinkron favorit',
    (tester) async {
      final detailRequests = <int>[];
      final api = mockApi((request) {
        if (request.url.path.endsWith('/games')) {
          return jsonResponse([
            gameJson(10, title: 'Main Shooter'),
            gameJson(20, title: 'Similar Buddy'),
            gameJson(30, title: 'Other Genre', genre: 'Strategy'),
          ]);
        }
        final id = int.parse(request.url.queryParameters['id']!);
        detailRequests.add(id);
        return jsonResponse(
          gameJson(id, title: id == 10 ? 'Main Shooter' : 'Similar Buddy'),
        );
      });

      await tester.pumpWidget(MyApp(api: api, store: MemoryStore()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Main Shooter').first);
      await tester.pumpAndSettle();
      expect(detailRequests, [10]);

      await tester.dragUntilVisible(
        find.text('Similar Buddy'),
        find.byType(SingleChildScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      expect(find.text('Game Serupa'), findsOneWidget);
      expect(find.text('Similar Buddy'), findsOneWidget);
      expect(find.text('Other Genre'), findsNothing);
      // Tidak meminta fetchDetail tambahan untuk kandidat rekomendasi
      expect(detailRequests, [10]);

      // Tap favorit pada kartu rekomendasi -> sinkron ke Detail kandidat
      await tester.tap(find.byTooltip('Tambahkan ke favorit').last);
      await tester.pumpAndSettle();

      // Tap rekomendasi membuka Detail kandidat
      await tester.tap(find.text('Similar Buddy'));
      await tester.pumpAndSettle();
      expect(detailRequests, [10, 20]);
      expect(find.byTooltip('Hapus dari favorit'), findsWidgets);
    },
  );

  test('T21 validasi URL website game ketat dan aman', () {
    expect(validGameWebsite('https://example.com/play')?.host, 'example.com');
    expect(validGameWebsite(' http://sub.example.org/game ')?.scheme, 'http');
    expect(validGameWebsite(''), isNull);
    expect(validGameWebsite('javascript:alert(1)'), isNull);
    expect(validGameWebsite('file:///etc/passwd'), isNull);
    expect(validGameWebsite('ftp://example.com'), isNull);
    expect(validGameWebsite('https://user:pass@example.com'), isNull);
    expect(validGameWebsite('https://example.com/has space'), isNull);
    expect(validGameWebsite('https://.'), isNull);
  });

  testWidgets(
    'T21 Detail membuka URL valid lewat adapter dan menangani kegagalan dengan aman',
    (tester) async {
      final opened = <Uri>[];
      var shouldSucceed = true;
      final api = mockApi((request) {
        if (request.url.path.endsWith('/games')) {
          return jsonResponse([
            {
              ...gameJson(1, title: 'Valid Web Game'),
              'game_url': 'https://play.example.com/go',
            },
            {
              ...gameJson(2, title: 'Bad Web Game'),
              'game_url': 'javascript:alert(1)',
            },
          ]);
        }
        final id = int.parse(request.url.queryParameters['id']!);
        return jsonResponse(
          id == 1
              ? {
                  ...gameJson(1, title: 'Valid Web Game'),
                  'game_url': 'https://play.example.com/go',
                }
              : {
                  ...gameJson(2, title: 'Bad Web Game'),
                  'game_url': 'javascript:alert(1)',
                },
        );
      });

      await tester.pumpWidget(
        MyApp(
          api: api,
          store: MemoryStore(),
          urlOpener: (uri) async {
            opened.add(uri);
            return shouldSucceed;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Game dengan URL valid
      await tester.tap(find.text('Valid Web Game').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Website game'));
      await tester.pumpAndSettle();
      expect(find.text('Website game'), findsOneWidget);
      expect(find.text('play.example.com'), findsOneWidget);

      await tester.tap(find.text('Website game'));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse('https://play.example.com/go')]);

      // Simulasikan opener gagal
      shouldSucceed = false;
      await tester.tap(find.text('Website game'));
      await tester.pumpAndSettle();
      expect(find.text('Website game gagal dibuka.'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Game dengan URL tidak valid -> tidak memanggil opener
      await tester.tap(find.text('Bad Web Game').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Website game tidak tersedia.'));
      await tester.pumpAndSettle();
      expect(find.text('Website game'), findsNothing);
      expect(find.text('Website game tidak tersedia.'), findsOneWidget);
    },
  );

  testWidgets(
    'T23 layar sempit dan text scaling pada Explore, Filter, Riwayat, dan Detail P1',
    (tester) async {
      tester.view.physicalSize = const Size(320, 620);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final api = mockApi((request) {
        final list = [
          {
            ...gameJson(
              1,
              title: 'Super Long Title Game For Small Viewport Testing',
            ),
            'game_url':
                'https://very-long-subdomain.example-game-portal.com/path',
          },
          gameJson(2, title: 'Similar Narrow Game'),
        ];
        return jsonResponse(
          request.url.path.endsWith('/games') ? list : list.first,
        );
      });

      await tester.pumpWidget(
        MyApp(api: api, store: MemoryStore(), urlOpener: (_) async => true),
      );
      await tester.pumpAndSettle();

      // Explore & Filter sheet
      await tester.tap(find.widgetWithText(NavigationDestination, 'Explore'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Filter Explore'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      // Detail P1 (Website + Game Serupa)
      final exploreScroll = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.scrollUntilVisible(
        find.textContaining('Super Long Title').first,
        150,
        scrollable: exploreScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Super Long Title').first);
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Game Serupa'),
        find.byType(SingleChildScrollView).first,
        const Offset(0, -250),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Library -> Riwayat
      await tester.tap(find.widgetWithText(NavigationDestination, 'Library'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('1 game dilihat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
