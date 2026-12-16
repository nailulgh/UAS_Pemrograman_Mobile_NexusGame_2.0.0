import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/detailgame.dart';
import '../model/game.dart';

class GameApiException implements Exception {
  const GameApiException(this.message);

  final String message;
}

class GameApiService {
  GameApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Future<List<Game>> fetchGames() async {
    final data = await _get('games');
    if (data is! List) throw _badData;
    final games = <int, Game>{};
    for (final item in data.whereType<Map<String, dynamic>>()) {
      try {
        final game = Game.fromJson(item);
        games.putIfAbsent(game.id, () => game);
      } on FormatException {
        // Keep valid entries when the source contains a malformed item.
      }
    }
    if (data.isNotEmpty && games.isEmpty) throw _badData;
    return List.unmodifiable(games.values);
  }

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

  static const _badData = GameApiException('Data dari FreeToGame tidak valid.');

  Future<Object?> _get(String path, [Map<String, String>? query]) async {
    try {
      final uri = Uri.https('www.freetogame.com', '/api/$path', query);
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw GameApiException(
          'FreeToGame gagal merespons (HTTP ${response.statusCode}).',
        );
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const GameApiException(
        'Waktu tunggu habis. Periksa koneksi internet.',
      );
    } on http.ClientException {
      throw const GameApiException(
        'Gagal terhubung. Periksa koneksi internet.',
      );
    } on FormatException {
      throw _badData;
    } on GameApiException {
      rethrow;
    } catch (_) {
      throw const GameApiException('Terjadi kesalahan saat memuat data game.');
    }
  }

  void close() => _client.close();
}

String apiMessage(Object? error) => error is GameApiException
    ? error.message
    : 'Terjadi kesalahan saat memuat data game.';
