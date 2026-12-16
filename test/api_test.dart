import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_teori_game_app/viewmodel/fetchgame.dart';

import 'fixtures.dart';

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

  test('T04 Detail mempertahankan spesifikasi parsial, status kosong dan galeri valid', () async {
    final api = GameApiService(
      client: MockClient(
        (_) async => jsonResponse({
          ...gameJson(12),
          'short_description': 'Ringkasan',
          'description': 'Deskripsi panjang.',
          'minimum_system_requirements': {
            'memory': '6 GB RAM',
            'graphics': 123,
          },
          'screenshots': [
            {'id': 1, 'image': 'https://example.invalid/01.png'},
            {'id': 2},
            {'id': '3', 'image': 'https://example.invalid/03.png'},
          ],
        }),
      ),
    );
    addTearDown(api.close);

    final game = await api.fetchDetail(12);
    expect(game.status, isEmpty);
    expect(game.description, 'Deskripsi panjang.');
    expect(game.minimumSystemRequirements?.memory, '6 GB RAM');
    expect(game.minimumSystemRequirements?.graphics, isNull);
    expect(game.screenshots.map((screenshot) => screenshot.id), [1]);
    expect(game.toSummary().toJson(), isNot(contains('description')));
    expect(game.toSummary().shortDescription, 'Ringkasan');
  });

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
