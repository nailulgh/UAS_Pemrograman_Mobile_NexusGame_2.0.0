import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../viewmodel/library_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/compare_button.dart';
import '../widgets/favorite_button.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.library,
    required this.history,
    required this.compare,
    required this.onBrowse,
    required this.onOpenCompare,
  });

  final LibraryViewModel library;
  final LibraryViewModel history;
  final ComparisonViewModel compare;
  final VoidCallback onBrowse;
  final VoidCallback onOpenCompare;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _favoriteSearch = TextEditingController();
  final _historySearch = TextEditingController();
  CollectionKind _segment = CollectionKind.favorites;

  bool get _history => _segment == CollectionKind.history;
  TextEditingController get _search =>
      _history ? _historySearch : _favoriteSearch;

  @override
  void dispose() {
    _favoriteSearch.dispose();
    _historySearch.dispose();
    super.dispose();
  }

  Future<void> _confirmReset(LibraryViewModel collection) async {
    final isHistory = collection.kind == CollectionKind.history;
    final corrupt = collection.state == RestoreState.corrupt;
    final target = isHistory ? 'riwayat' : 'favorit';
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(corrupt ? 'Reset $target?' : 'Hapus semua riwayat?'),
        content: Text(
          corrupt
              ? 'Data $target yang rusak akan diganti dengan koleksi kosong.'
              : 'Seluruh riwayat kunjungan akan dihapus. Favorit tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(corrupt ? 'Reset' : 'Hapus semua'),
          ),
        ],
      ),
    );
    if (!mounted || accepted != true) return;
    await _perform(
      corrupt ? collection.resetCorrupt : collection.clear,
      success: isHistory ? 'Riwayat dikosongkan.' : 'Favorit direset.',
      failure: isHistory
          ? 'Riwayat gagal dikosongkan.'
          : 'Favorit gagal direset.',
    );
  }

  Future<void> _perform(
    Future<SaveResult> Function() mutate, {
    required String success,
    required String failure,
  }) async {
    final result = await mutate();
    if (!mounted || result == SaveResult.unchanged) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(result == SaveResult.changed ? success : failure),
        action: result == SaveResult.failed
            ? SnackBarAction(
                label: 'Coba lagi',
                onPressed: () =>
                    _perform(mutate, success: success, failure: failure),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = _history ? widget.history : widget.library;
    final label = _history ? 'riwayat' : 'favorit';
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: collection,
        builder: (context, _) {
          final entries = collection.entries;
          final matches = entries
              .where((entry) => entry.game.matchesQuery(_search.text))
              .toList();
          return CustomScrollView(
            key: PageStorageKey(_segment),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Koleksi Saya',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Favorit'),
                            selected: !_history,
                            onSelected: (_) =>
                                _select(CollectionKind.favorites),
                          ),
                          ChoiceChip(
                            label: const Text('Riwayat'),
                            selected: _history,
                            onSelected: (_) => _select(CollectionKind.history),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (collection.state == RestoreState.loading)
                SliverToBoxAdapter(
                  child: PageMessage('Memuat $label…', loading: true),
                )
              else if (collection.state != RestoreState.ready)
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      PageMessage(
                        collection.state == RestoreState.corrupt
                            ? 'Data $label rusak atau formatnya tidak dikenal.'
                            : 'Penyimpanan $label gagal dibaca.',
                        action: 'Coba lagi',
                        onAction: collection.busy ? null : collection.restore,
                      ),
                      if (collection.state == RestoreState.corrupt)
                        TextButton(
                          onPressed: collection.busy
                              ? null
                              : () => _confirmReset(collection),
                          child: Text('Reset $label'),
                        ),
                    ],
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _history
                                  ? '${entries.length} game dilihat'
                                  : '${entries.length} game tersimpan',
                            ),
                            if (_history && entries.isNotEmpty)
                              TextButton(
                                onPressed: collection.busy
                                    ? null
                                    : () => _confirmReset(collection),
                                child: const Text('Hapus semua'),
                              ),
                          ],
                        ),
                        if (entries.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          GameSearch(
                            controller: _search,
                            label: _history
                                ? 'Cari di riwayat'
                                : 'Cari di koleksi',
                            onChanged: (_) => setState(() {}),
                          ),
                          if (_search.text.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('${matches.length} hasil pencarian'),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                if (entries.isEmpty)
                  SliverToBoxAdapter(
                    child: PageMessage(
                      _history
                          ? 'Belum ada game dilihat'
                          : 'Belum ada game tersimpan',
                      icon: _history ? Icons.history : Icons.favorite_border,
                      action: 'Jelajahi Game',
                      onAction: widget.onBrowse,
                    ),
                  )
                else if (matches.isEmpty)
                  SliverToBoxAdapter(
                    child: PageMessage(
                      'Tidak ada $label yang cocok.',
                      icon: Icons.search_off,
                      action: 'Hapus pencarian',
                      onAction: () => setState(_search.clear),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final entry = matches[index];
                        final game = entry.game;
                        return GameCard(
                          game,
                          key: ValueKey(game.id),
                          caption: _history
                              ? _viewedAt(context, entry.time)
                              : null,
                          actions: _history
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CompareButton(
                                          game,
                                          widget.compare,
                                          onOpenCompare: widget.onOpenCompare,
                                        ),
                                        FavoriteButton(game, widget.library),
                                      ],
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus dari riwayat',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: textSecondary,
                                      ),
                                      onPressed: collection.busy
                                          ? null
                                          : () => _perform(
                                              () => collection.remove(game.id),
                                              success:
                                                  'Game dihapus dari riwayat.',
                                              failure: 'Riwayat gagal diubah.',
                                            ),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CompareButton(
                                      game,
                                      widget.compare,
                                      onOpenCompare: widget.onOpenCompare,
                                    ),
                                    FavoriteButton(game, widget.library),
                                  ],
                                ),
                        );
                      },
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _select(CollectionKind kind) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _segment = kind);
  }

  String _viewedAt(BuildContext context, DateTime timestamp) {
    final local = timestamp.toLocal();
    final material = MaterialLocalizations.of(context);
    final date = material.formatMediumDate(local);
    final time = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return 'Terakhir dilihat $date, $time';
  }
}
