import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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
