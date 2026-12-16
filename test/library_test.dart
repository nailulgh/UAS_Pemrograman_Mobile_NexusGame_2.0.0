import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:uts_teori_game_app/main.dart';
import 'package:uts_teori_game_app/model/game.dart';
import 'package:uts_teori_game_app/viewmodel/library_viewmodel.dart';

import 'memory_store.dart';
import 'fixtures.dart';

void main() {
  test('T09 dua penulisan serentak, dedup add dan restore UTC', () async {
    final store = MemoryStore();
    var tick = 0;
    final library = LibraryViewModel(
      store,
      now: () => DateTime.utc(2026, 12, 16, 1, 0, tick++),
    );
    addTearDown(library.dispose);
    await library.restore();
    const a = Game(id: 3, title: 'A');
    const b = Game(id: 4, title: 'B');
    final result = await Future.wait([
      library.add(a),
      library.add(b),
      library.add(a),
    ]);
    expect(result, [
      SaveResult.changed,
      SaveResult.changed,
      SaveResult.unchanged,
    ]);
    expect(store.writes, 2);
    final restarted = LibraryViewModel(store);
    addTearDown(restarted.dispose);
    await restarted.restore();
    expect(restarted.entries.map((entry) => entry.game.id), [4, 3]);
    expect(restarted.entries.every((entry) => entry.time.isUtc), isTrue);
    store.failWrites = true;
    expect(await library.remove(4), SaveResult.failed);
    expect(library.isFavorite(4), isTrue);
  });

  test('T08 snapshot rusak dipertahankan sampai reset eksplisit', () async {
    final store = MemoryStore();
    const raw =
        '{"schemaVersion":1,"favorites":[{"game":{"id":5,"title":"A"},"addedAt":"2026-02-30T01:00:00Z"}]}';
    store.values[LibraryViewModel.key] = raw;
    final library = LibraryViewModel(store);
    addTearDown(library.dispose);
    await library.restore();
    expect(library.state, RestoreState.corrupt);
    expect(await library.add(const Game(id: 3, title: 'A')), SaveResult.failed);
    expect(store.values[LibraryViewModel.key], raw);
    expect(await library.resetCorrupt(), SaveResult.changed);
    expect(library.entries, isEmpty);
  });

  testWidgets(
    'T06/T15/T25 favorit sinkron, Detail back, pencarian dan tab terjaga',
    (tester) async {
      final store = MemoryStore();
      final requests = <Uri>[];
      final source = gameJson(81, title: 'Orbit');
      final api = mockApi((request) {
        requests.add(request.url);
        return jsonResponse(
          request.url.path.endsWith('/games') ? [source] : source,
        );
      });
      await tester.pumpWidget(MyApp(api: api, store: store));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' Orbit ');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambahkan ke favorit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('1 game tersimpan'), findsOneWidget);
      for (final term in ['Missing', 'studio', 'Shooter', 'orbit']) {
        await tester.enterText(find.byType(TextField), term);
        await tester.pumpAndSettle();
        expect(
          find.text(
            term == 'Missing' ? '0 hasil pencarian' : '1 hasil pencarian',
          ),
          findsOneWidget,
        );
      }
      await tester.tap(find.text('Orbit'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['id'], '81');
      await tester.tap(find.byTooltip('Hapus dari favorit'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('0 game tersimpan'), findsOneWidget);
      expect(find.text('Belum ada game tersimpan'), findsOneWidget);
      await tester.tap(find.text('Jelajahi Game'));
      await tester.pumpAndSettle();
      expect(find.text('Jelajahi genre'), findsOneWidget);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, ' Orbit '), findsOneWidget);
      expect(find.byTooltip('Tambahkan ke favorit'), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(3));
      expect(
        requests.where((uri) => uri.path.endsWith('/games')),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'T07/T08 snapshot tampil saat katalog gagal, write gagal dapat dicoba lagi',
    (tester) async {
      final store = MemoryStore()
        ..values[LibraryViewModel.key] = jsonEncode({
          'schemaVersion': 1,
          'favorites': [
            {'game': gameJson(88), 'addedAt': '2026-12-16T01:00:00Z'},
            {'game': gameJson(89), 'addedAt': '2026-12-16T02:00:00Z'},
          ],
        })
        ..failWrites = true;
      final api = mockApi((_) => throw http.ClientException('offline'));
      await tester.pumpWidget(MyApp(api: api, store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Game 89')).dy,
        lessThan(tester.getTopLeft(find.text('Game 88')).dy),
      );
      await tester.tap(find.byTooltip('Hapus dari favorit').first);
      await tester.pumpAndSettle();
      expect(find.text('Favorit gagal disimpan.'), findsOneWidget);
      expect(find.text('2 game tersimpan'), findsOneWidget);
      store.failWrites = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('1 game tersimpan'), findsOneWidget);
      await tester.tap(find.text('Game 88'));
      await tester.pumpAndSettle();
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    },
  );

  testWidgets(
    'T16 layar sempit, skala 1,8, judul/CPU panjang dan fallback gambar',
    (tester) async {
      tester.view.physicalSize = const Size(320, 620);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final source = {
        ...gameJson(81, title: List.filled(10, 'Judul game panjang').join(' ')),
        'thumbnail': 'https://example.invalid/artwork.png',
        'minimum_system_requirements': {
          'processor': List.filled(
            10,
            'Nama CPU yang panjang sekali',
          ).join(' '),
        },
      };
      final api = mockApi(
        (request) => jsonResponse(
          request.url.path.endsWith('/games') ? [source] : source,
        ),
      );
      await tester.pumpWidget(MyApp(api: api, store: MemoryStore()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Menembak'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Menembak'));
      await tester.pumpAndSettle();
      final scroll = find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first;
      final title = find.textContaining('Judul game panjang');
      await tester.scrollUntilVisible(title, 180, scrollable: scroll);
      expect(title, findsOneWidget);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed('/detail', arguments: 81);
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget);
      await tester.dragUntilVisible(
        find.textContaining('Nama CPU yang panjang sekali'),
        find.byType(SingleChildScrollView).first,
        const Offset(0, -260),
      );
      expect(
        find.textContaining('Nama CPU yang panjang sekali'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
