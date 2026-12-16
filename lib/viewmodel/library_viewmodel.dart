import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../model/game.dart';
import '../service/snapshot_store.dart';

typedef SavedGame = ({Game game, DateTime time});

enum CollectionKind {
  favorites('nexusgame.library.v1', 'favorites', 'addedAt'),
  history('nexusgame.history.v1', 'entries', 'lastViewedAt');

  const CollectionKind(this.key, this.listField, this.timeField);
  final String key;
  final String listField;
  final String timeField;
}

enum RestoreState { loading, ready, unavailable, corrupt }

enum SaveResult { changed, unchanged, failed }

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel(
    this._store, {
    DateTime Function()? now,
    this.kind = CollectionKind.favorites,
  }) : _now = now ?? DateTime.now;

  static const key = 'nexusgame.library.v1';
  final CollectionKind kind;
  final SnapshotStore _store;
  final DateTime Function() _now;
  Future<void> _writes = Future.value();
  Future<void>? _restoring;
  bool _disposed = false;
  int _pending = 0;
  RestoreState state = RestoreState.loading;
  List<SavedGame> _entries = const [];

  List<SavedGame> get entries => _entries;
  bool get busy => _pending > 0;
  bool isFavorite(int id) => _entries.any((entry) => entry.game.id == id);

  Future<void> restore() {
    if (busy || state == RestoreState.ready || _disposed) return Future.value();
    return _restoring ??= _restore().whenComplete(() => _restoring = null);
  }

  Future<void> _restore() async {
    state = RestoreState.loading;
    _notify();
    try {
      final raw = await _store.read(kind.key);
      _entries = raw == null ? const [] : _decode(raw);
      state = RestoreState.ready;
    } on FormatException {
      state = RestoreState.corrupt;
    } catch (_) {
      state = RestoreState.unavailable;
    } finally {
      _notify();
    }
  }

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

  Future<SaveResult> remove(int id) => _queue(() {
    if (!isFavorite(id)) return null;
    return _entries.where((entry) => entry.game.id != id).toList();
  });

  Future<SaveResult> clear() =>
      _queue(() => _entries.isEmpty ? null : const []);

  List<SavedGame> _limited(List<SavedGame> entries) =>
      kind == CollectionKind.history && entries.length > 50
      ? entries.sublist(0, 50)
      : entries;

  Future<SaveResult> resetCorrupt() =>
      _queue(() => const [], requiredState: RestoreState.corrupt);

  Future<SaveResult> _queue(
    List<SavedGame>? Function() next, {
    RestoreState requiredState = RestoreState.ready,
  }) {
    _pending++;
    final operation = _writes.then((_) async {
      try {
        if (_disposed || state != requiredState) return SaveResult.failed;
        final updated = next();
        if (updated == null) return SaveResult.unchanged;
        await _store.write(
          kind.key,
          jsonEncode({
            'schemaVersion': 1,
            kind.listField: [
              for (final entry in updated)
                {
                  'game': entry.game.toJson(),
                  kind.timeField: entry.time.toIso8601String(),
                },
            ],
          }),
        );
        _entries = List.unmodifiable(updated);
        state = RestoreState.ready;
        return SaveResult.changed;
      } catch (_) {
        return SaveResult.failed;
      } finally {
        _pending--;
        _notify();
      }
    });
    _writes = operation.then<void>((_) {});
    _notify();
    return operation;
  }

  List<SavedGame> _decode(String raw) {
    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic> ||
        json['schemaVersion'] is! int ||
        json['schemaVersion'] != 1 ||
        json[kind.listField] is! List) {
      throw const FormatException('Format koleksi tidak valid');
    }
    final ids = <int>{};
    final entries = <SavedGame>[];
    for (final item in json[kind.listField] as List) {
      if (item is! Map<String, dynamic> ||
          item['game'] is! Map<String, dynamic>) {
        throw const FormatException('Entri koleksi tidak valid');
      }
      final game = Game.fromJson(item['game'] as Map<String, dynamic>);
      if (!ids.add(game.id)) throw const FormatException('ID favorit ganda');
      entries.add((game: game, time: _timestamp(item[kind.timeField])));
    }
    final ordered = entries.indexed.toList()
      ..sort((a, b) {
        final byTime = b.$2.time.compareTo(a.$2.time);
        return byTime == 0 ? a.$1.compareTo(b.$1) : byTime;
      });
    return List.unmodifiable(_limited(ordered.map((item) => item.$2).toList()));
  }

  static DateTime _timestamp(Object? value) {
    final match = value is String
        ? RegExp(r'^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(?:\.\d{1,6})?Z$')
              .firstMatch(value)
        : null;
    final time = match == null ? null : DateTime.tryParse(match.group(0)!);
    if (time == null || time.toIso8601String().substring(0, 19) != match![1]) {
      throw const FormatException('Waktu penyimpanan tidak valid');
    }
    return time;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
