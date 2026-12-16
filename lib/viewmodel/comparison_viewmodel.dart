import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/detailgame.dart';
import '../model/game.dart';
import 'fetchgame.dart';

class CompareSlot {
  const CompareSlot({
    this.summary,
    this.detail,
    this.loading = false,
    this.error,
    this.generation = 0,
  });

  final Game? summary;
  final DetailGame? detail;
  final bool loading;
  final String? error;
  final int generation;

  bool get hasSelection => summary != null;
  bool get hasValidDetail =>
      summary != null &&
      detail != null &&
      detail!.id == summary!.id &&
      !loading &&
      error == null;
}

enum AddCompareStatus { addedToA, addedToB, alreadySelected, slotsFull }

class ComparisonViewModel extends ChangeNotifier {
  ComparisonViewModel(this._api);

  final GameApiService _api;
  bool _disposed = false;
  CompareSlot _slotA = const CompareSlot();
  CompareSlot _slotB = const CompareSlot();

  CompareSlot get slotA => _slotA;
  CompareSlot get slotB => _slotB;
  List<CompareSlot> get slots => [_slotA, _slotB];

  CompareSlot slot(int index) => index == 0 ? _slotA : _slotB;

  bool contains(int id) => _slotA.summary?.id == id || _slotB.summary?.id == id;

  int? excludedIdFor(int index) =>
      index == 0 ? _slotB.summary?.id : _slotA.summary?.id;

  bool get bothReady => _slotA.hasValidDetail && _slotB.hasValidDetail;

  AddCompareStatus tryAdd(Game game) {
    if (game.id <= 0 || game.title.trim().isEmpty) {
      return AddCompareStatus.alreadySelected;
    }
    if (contains(game.id)) return AddCompareStatus.alreadySelected;
    if (_slotA.summary == null) {
      selectSlot(0, game);
      return AddCompareStatus.addedToA;
    }
    if (_slotB.summary == null) {
      selectSlot(1, game);
      return AddCompareStatus.addedToB;
    }
    return AddCompareStatus.slotsFull;
  }

  void selectSlot(int index, Game game) {
    if (index != 0 && index != 1) return;
    if (game.id <= 0 || game.title.trim().isEmpty) return;
    if (excludedIdFor(index) == game.id) return;
    final token = slot(index).generation + 1;
    _setSlot(
      index,
      CompareSlot(summary: game, loading: true, generation: token),
    );
    _notify();
    unawaited(_fetch(index, game.id, token));
  }

  void retrySlot(int index) {
    final current = slot(index);
    final summary = current.summary;
    if (summary == null) return;
    selectSlot(index, summary);
  }

  void removeSlot(int index) {
    if (index != 0 && index != 1) return;
    final token = slot(index).generation + 1;
    _setSlot(index, CompareSlot(generation: token));
    _notify();
  }

  void reset() {
    _slotA = CompareSlot(generation: _slotA.generation + 1);
    _slotB = CompareSlot(generation: _slotB.generation + 1);
    _notify();
  }

  Future<void> _fetch(int index, int id, int token) async {
    try {
      final detail = await _api.fetchDetail(id);
      if (_disposed) return;
      final current = slot(index);
      if (current.generation != token || current.summary?.id != id) return;
      _setSlot(
        index,
        CompareSlot(
          summary: current.summary,
          detail: detail,
          loading: false,
          generation: token,
        ),
      );
    } catch (error) {
      if (_disposed) return;
      final current = slot(index);
      if (current.generation != token || current.summary?.id != id) return;
      _setSlot(
        index,
        CompareSlot(
          summary: current.summary,
          loading: false,
          error: apiMessage(error),
          generation: token,
        ),
      );
    }
    _notify();
  }

  void _setSlot(int index, CompareSlot value) {
    if (index == 0) {
      _slotA = value;
    } else {
      _slotB = value;
    }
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
