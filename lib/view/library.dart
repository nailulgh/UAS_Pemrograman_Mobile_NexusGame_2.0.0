import 'package:material_ui/material_ui.dart';

import '../viewmodel/library_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.library, required this.onBrowse});

  final LibraryViewModel library;
  final VoidCallback onBrowse;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _confirmReset() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset favorit?'),
        content: const Text(
          'Data favorit yang rusak akan diganti dengan koleksi kosong.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (!mounted || accepted != true) return;
    final result = await widget.library.resetCorrupt();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == SaveResult.changed
              ? 'Favorit direset.'
              : 'Favorit gagal direset. Coba lagi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListenableBuilder(
      listenable: widget.library,
      builder: (context, _) {
        final library = widget.library;
        final entries = library.entries;
        final matches = entries
            .where((entry) => entry.game.matchesQuery(_search.text))
            .toList();
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  'Koleksi Saya',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            if (library.state == RestoreState.loading)
              const SliverToBoxAdapter(
                child: PageMessage('Memuat favorit…', loading: true),
              )
            else if (library.state != RestoreState.ready)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    PageMessage(
                      library.state == RestoreState.corrupt
                          ? 'Data favorit rusak atau formatnya tidak dikenal.'
                          : 'Penyimpanan favorit gagal dibaca.',
                      action: 'Coba lagi',
                      onAction: library.busy ? null : library.restore,
                    ),
                    if (library.state == RestoreState.corrupt)
                      TextButton(
                        onPressed: library.busy ? null : _confirmReset,
                        child: const Text('Reset favorit'),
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
                      Text('${entries.length} game tersimpan'),
                      if (entries.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        GameSearch(
                          controller: _search,
                          label: 'Cari di koleksi',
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
                    'Belum ada game tersimpan',
                    icon: Icons.favorite_border,
                    action: 'Jelajahi Game',
                    onAction: widget.onBrowse,
                  ),
                )
              else if (matches.isEmpty)
                SliverToBoxAdapter(
                  child: PageMessage(
                    'Tidak ada favorit yang cocok.',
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
                      final game = matches[index].game;
                      return GameCard(
                        game,
                        key: ValueKey(game.id),
                        actions: FavoriteButton(game, library),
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
