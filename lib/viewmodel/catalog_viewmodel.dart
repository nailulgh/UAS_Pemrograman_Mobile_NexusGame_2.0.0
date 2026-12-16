import 'package:flutter/foundation.dart';

import '../model/game.dart';
import 'fetchgame.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this._api);

  final GameApiService _api;
  List<Game>? games;
  String? error;
  bool loading = false;
  bool _disposed = false;

  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      games = await _api.fetchGames();
    } catch (exception) {
      error = apiMessage(exception);
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
