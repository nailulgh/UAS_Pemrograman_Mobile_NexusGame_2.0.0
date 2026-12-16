import 'package:uts_teori_game_app/service/snapshot_store.dart';

class MemoryStore implements SnapshotStore {
  final values = <String, String>{};
  bool failWrites = false;
  int writes = 0;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('write failed');
    values[key] = value;
    writes++;
  }
}
