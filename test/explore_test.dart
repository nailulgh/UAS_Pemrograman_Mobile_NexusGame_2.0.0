import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_teori_game_app/main.dart';
import 'package:uts_teori_game_app/model/game.dart';
import 'package:uts_teori_game_app/util/discovery.dart';

import 'fixtures.dart';
import 'memory_store.dart';

void main() {
  test('T17 kategori dinamis, platform gabungan, query AND dan urutan deterministik', () {
    const games = [
      Game(
        id: 4,
        title: 'Beta',
        genre: ' Shooter ',
        platform: 'PC (Windows), Web Browser',
        releaseDate: '2024-02-29',
      ),
      Game(
        id: 3,
        title: 'alpha',
        genre: 'Shooter',
        developer: 'Space',
        platform: 'PC',
        releaseDate: '2023-02-29',
      ),
      Game(id: 2, title: 'Alpha', genre: 'RPG', releaseDate: '2024-02-29'),
      Game(
        id: 1,
        title: 'Delta',
        genre: 'RPG',
        platform: 'Web Browser',
        releaseDate: '2020-01-01',
      ),
    ];
    expect(gameGenres(games), ['RPG', 'Shooter']);
    expect(gamePlatforms(games.first.platform), {
      PlatformFilter.pc,
      PlatformFilter.browser,
    });
    expect(gamePlatforms(''), {PlatformFilter.other});
    expect(
      discoverGames(games, ' SPACE ', (
        genre: 'shooter',
        platform: PlatformFilter.pc,
        sort: GameSort.source,
      )).map((x) => x.id),
      [3],
    );
    expect(
      discoverGames(games, ' SPACE ', (
        genre: 'Shooter',
        platform: PlatformFilter.browser,
        sort: GameSort.source,
      )),
      isEmpty,
    );
    List<int> sorted(GameSort sort) => discoverGames(games, '', (
      genre: null,
      platform: PlatformFilter.all,
      sort: sort,
    )).map((x) => x.id).toList();
    expect(sorted(GameSort.newest), [2, 4, 1, 3]);
    expect(sorted(GameSort.oldest), [1, 2, 4, 3]);
    expect(sorted(GameSort.titleAsc), [2, 3, 4, 1]);
    expect(sorted(GameSort.titleDesc), [1, 4, 2, 3]);
    expect(sorted(GameSort.source), [4, 3, 2, 1]);
  });

  testWidgets(
    'T17/T22 CTA Explore, cancel/apply/reset, count dan state Home independen',
    (tester) async {
      var requests = 0;
      final api = mockApi((_) {
        requests++;
        return jsonResponse([
          for (var id = 1; id <= 40; id++)
            {
              ...gameJson(id),
              'platform': id == 1 ? 'Web Browser' : 'PC (Windows), Web Browser',
            },
          gameJson(41, title: 'Taktik', genre: 'Strategy'),
        ]);
      });
      await tester.pumpWidget(MyApp(api: api, store: MemoryStore()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Menembak'));
      await tester.pumpAndSettle();
      expect(find.text('40 hasil'), findsOneWidget);
      await tester.tap(find.text('Jelajahi'));
      await tester.pumpAndSettle();
      expect(find.text('41 hasil'), findsOneWidget);
      expect(find.text('Jelajahi genre'), findsOneWidget);
      Future<void> filter() async {
        await tester.tap(find.byTooltip('Filter Explore'));
        await tester.pumpAndSettle();
      }

      await tester.enterText(find.byType(TextField), '  game 1  ');
      await tester.pumpAndSettle();
      expect(find.text('11 hasil'), findsOneWidget);
      await filter();
      await tester.tap(find.text('PC'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('11 hasil'), findsOneWidget);
      await filter();
      await tester.tap(find.text('PC'));
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text('10 hasil'), findsOneWidget);
      await filter();
      await tester.tap(find.text('Reset'));
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();
      expect(find.text('11 hasil'), findsOneWidget);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
      await tester.pumpAndSettle();
      expect(find.text('40 hasil'), findsOneWidget);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Explore'));
      await tester.pumpAndSettle();
      expect(find.text('11 hasil'), findsOneWidget);
      expect(requests, 1);
    },
  );
}
