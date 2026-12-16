import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_teori_game_app/main.dart';
import 'package:uts_teori_game_app/viewmodel/fetchgame.dart';

Map<String, Object?> gameJson(
  int id, {
  String? title,
  String genre = 'Shooter',
}) => {
  'id': id,
  'title': title ?? 'Game $id',
  'genre': genre,
  'developer': 'Studio $id',
  'platform': 'PC (Windows), Web Browser',
};

http.Response jsonResponse(Object? data) => http.Response(
  jsonEncode(data),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

GameApiService mockApi(
  FutureOr<http.Response> Function(http.Request) response,
) {
  final api = GameApiService(
    client: MockClient((request) async => response(request)),
  );
  addTearDown(api.close);
  return api;
}

void main() {
  testWidgets('T01/T03 katalog lengkap, pencarian dan genre lokal', (
    tester,
  ) async {
    final result = Completer<http.Response>();
    var requests = 0;
    final api = mockApi((_) {
      requests++;
      return result.future;
    });
    await tester.pumpWidget(MyApp(api: api));
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Memuat katalog game…'), findsOneWidget);
    result.complete(
      jsonResponse([
        for (var id = 1; id <= 43; id++) gameJson(id),
        gameJson(44, title: 'Game Strategi', genre: 'Strategy'),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Game Unggulan'), findsOneWidget);
    expect(find.text('44 hasil'), findsOneWidget);
    await tester.tap(find.text('Menembak'));
    await tester.pumpAndSettle();
    expect(find.text('43 hasil'), findsOneWidget);
    expect(find.text('Game Unggulan'), findsNothing);
    final vertical = find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Game 43'),
      450,
      scrollable: vertical,
    );
    expect(find.text('Game 43'), findsOneWidget);
    await tester.dragUntilVisible(
      find.byType(TextField),
      vertical,
      const Offset(0, 800),
    );
    await tester.enterText(find.byType(TextField), '  sTuDiO 43  ');
    await tester.pumpAndSettle();
    expect(find.text('1 hasil'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'game strategi');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada game yang cocok.'), findsOneWidget);
    expect(requests, 1);
  });

  testWidgets('T02 error dan retry katalog, lalu respons kosong', (
    tester,
  ) async {
    var requests = 0;
    final api = mockApi(
      (_) => ++requests == 1 ? http.Response('', 500) : jsonResponse([]),
    );
    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada data game dari API.'), findsOneWidget);
    expect(requests, 2);
  });

  testWidgets(
    'T04/T05 Detail memvalidasi ID, menampilkan data opsional dan selalu punya back',
    (tester) async {
      final detailIds = <String?>[];
      var detailRequest = 0;
      final api = mockApi((request) {
        if (request.url.path.endsWith('/games')) {
          return jsonResponse([gameJson(77)]);
        }
        detailIds.add(request.url.queryParameters['id']);
        return jsonResponse({
          ...gameJson(++detailRequest == 1 ? 77 : 78),
          'status': 'Retired',
          'screenshots': null,
        });
      });
      await tester.pumpWidget(MyApp(api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Game 77').first);
      await tester.pumpAndSettle();
      expect(find.text('PC (Windows), Web Browser'), findsOneWidget);
      expect(find.text('Status: Retired'), findsOneWidget);
      expect(
        find.text('Spesifikasi minimum tidak tersedia dari sumber data.'),
        findsOneWidget,
      );
      expect(find.text('Tangkapan layar tidak tersedia.'), findsOneWidget);
      expect(detailIds, ['77']);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      for (final args in [null, '77', 0, 77]) {
        navigator.pushNamed('/detail', arguments: args);
        await tester.pumpAndSettle();
        expect(
          find.text(
            args == 77
                ? 'Data dari FreeToGame tidak valid.'
                : 'ID game tidak valid.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
      expect(detailIds, ['77', '77']);
    },
  );
}
