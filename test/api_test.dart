import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_teori_game_app/viewmodel/fetchgame.dart';

import 'widget_test.dart' show gameJson, jsonResponse;

void main() {
  test(
    'T01 respons valid dipertahankan meski ada item rusak atau ganda',
    () async {
      final api = GameApiService(
        client: MockClient(
          (_) async => jsonResponse([
            gameJson(3),
            gameJson(-1),
            null,
            gameJson(3),
            {'id': '4'},
            gameJson(5),
          ]),
        ),
      );
      addTearDown(api.close);
      expect((await api.fetchGames()).map((game) => game.id), [3, 5]);
    },
  );

  test('T02 timeout, JSON cacat, root salah, dan katalog rusak', () async {
    final fixtures = [
      http.Response('{', 200),
      jsonResponse({'games': []}),
      jsonResponse([
        {'id': -3},
      ]),
    ];
    for (final fixture in fixtures) {
      final api = GameApiService(client: MockClient((_) async => fixture));
      addTearDown(api.close);
      await expectLater(api.fetchGames(), throwsA(isA<GameApiException>()));
    }
    final stalled = Completer<http.Response>();
    final api = GameApiService(
      client: MockClient((_) => stalled.future),
      timeout: const Duration(milliseconds: 10),
    );
    addTearDown(api.close);
    await expectLater(
      api.fetchGames(),
      throwsA(
        isA<GameApiException>().having(
          (error) => error.message,
          'message',
          contains('Waktu tunggu'),
        ),
      ),
    );
    stalled.complete(jsonResponse([]));
  });
}
