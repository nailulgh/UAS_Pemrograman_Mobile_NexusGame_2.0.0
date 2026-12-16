import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';
import '../util/discovery.dart';
import '../viewmodel/catalog_viewmodel.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../viewmodel/library_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/compare_button.dart';
import '../widgets/favorite_button.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.catalog,
    required this.library,
    required this.compare,
    required this.onOpenCompare,
  });

  final CatalogViewModel catalog;
  final LibraryViewModel library;
  final ComparisonViewModel compare;
  final VoidCallback onOpenCompare;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  ExploreFilter _filter = defaultExploreFilter;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _change(VoidCallback update) {
    setState(update);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _openFilters(
    List<String> genres,
    List<PlatformFilter> platforms,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showModalBottomSheet<ExploreFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: bgElevated,
      builder: (_) =>
          _FilterSheet(initial: _filter, genres: genres, platforms: platforms),
    );
    if (mounted && result != null) _change(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListenableBuilder(
      listenable: widget.catalog,
      builder: (context, _) {
        final catalog = widget.catalog;
        final games = catalog.games ?? const <Game>[];
        final genres = gameGenres(games);
        final platforms = [
          PlatformFilter.all,
          PlatformFilter.pc,
          PlatformFilter.browser,
          if (games.any(
            (game) =>
                gamePlatforms(game.platform).contains(PlatformFilter.other),
          ))
            PlatformFilter.other,
        ];
        final results = discoverGames(games, _search.text, _filter);
        return CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _header(genres, platforms)),
            if (catalog.loading)
              const SliverToBoxAdapter(
                child: PageMessage('Memuat katalog game…', loading: true),
              )
            else if (catalog.error != null)
              SliverToBoxAdapter(
                child: PageMessage(
                  catalog.error!,
                  icon: Icons.cloud_off_outlined,
                  action: 'Coba lagi',
                  onAction: catalog.load,
                ),
              )
            else if (games.isEmpty)
              SliverToBoxAdapter(
                child: PageMessage(
                  'Tidak ada data game dari API.',
                  action: 'Muat ulang',
                  onAction: catalog.load,
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${results.length} hasil',
                    style: const TextStyle(color: brandSecondary),
                  ),
                ),
              ),
              if (results.isEmpty)
                SliverToBoxAdapter(
                  child: PageMessage(
                    'Tidak ada game yang cocok.',
                    icon: Icons.search_off,
                    action: 'Bersihkan semua',
                    onAction: () => _change(() {
                      _filter = defaultExploreFilter;
                      _search.clear();
                    }),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.crossAxisExtent >=
                              MediaQuery.textScalerOf(context).scale(620)
                          ? 2
                          : 1;
                      return SliverList.builder(
                        itemCount: (results.length + columns - 1) ~/ columns,
                        itemBuilder: (context, index) {
                          final first = index * columns;
                          final card = _card(results[first]);
                          if (columns == 1) return card;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: card),
                              const SizedBox(width: 12),
                              Expanded(
                                child: first + 1 < results.length
                                    ? _card(results[first + 1])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          );
                        },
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

  Widget _card(Game game) => GameCard(
    game,
    key: ValueKey(game.id),
    actions: Row(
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

  Widget _header(List<String> genres, List<PlatformFilter> platforms) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Explore', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GameSearch(
                    controller: _search,
                    label: 'Cari di Explore',
                    onChanged: (_) => _change(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => _openFilters(genres, platforms),
                  tooltip: 'Filter Explore',
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
          ],
        ),
      ),
      if (genres.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            'Jelajahi genre',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              for (final genre in <String?>[null, ...genres])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(genre ?? 'Semua genre'),
                    selected: _filter.genre == genre,
                    onSelected: (_) => _change(
                      () => _filter = (
                        genre: genre,
                        platform: _filter.platform,
                        sort: _filter.sort,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _filter.platform.label,
              style: const TextStyle(color: textSecondary),
            ),
            PopupMenuButton<GameSort>(
              tooltip: 'Ubah urutan',
              initialValue: _filter.sort,
              onSelected: (sort) => _change(
                () => _filter = (
                  genre: _filter.genre,
                  platform: _filter.platform,
                  sort: sort,
                ),
              ),
              itemBuilder: (_) => [
                for (final sort in GameSort.values)
                  PopupMenuItem(value: sort, child: Text(sort.label)),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _filter.sort.label,
                      style: const TextStyle(color: brandSecondary),
                    ),
                    const Icon(Icons.arrow_drop_down, color: brandSecondary),
                  ],
                ),
              ),
            ),
            if (_filter != defaultExploreFilter || _search.text.isNotEmpty)
              TextButton(
                onPressed: () => _change(() {
                  _filter = defaultExploreFilter;
                  _search.clear();
                }),
                child: const Text('Bersihkan semua'),
              ),
          ],
        ),
      ),
    ],
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.initial,
    required this.genres,
    required this.platforms,
  });

  final ExploreFilter initial;
  final List<String> genres;
  final List<PlatformFilter> platforms;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ExploreFilter _draft = widget.initial;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: .9,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter Explore',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Batal',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              children: [
                _group(
                  'Genre',
                  <String?>[null, ...widget.genres],
                  _draft.genre,
                  (genre) => genre ?? 'Semua genre',
                  (genre) => setState(
                    () => _draft = (
                      genre: genre,
                      platform: _draft.platform,
                      sort: _draft.sort,
                    ),
                  ),
                ),
                _group(
                  'Platform',
                  widget.platforms,
                  _draft.platform,
                  (option) => option.label,
                  (platform) => setState(
                    () => _draft = (
                      genre: _draft.genre,
                      platform: platform,
                      sort: _draft.sort,
                    ),
                  ),
                ),
                _group(
                  'Urutkan',
                  GameSort.values,
                  _draft.sort,
                  (option) => option.label,
                  (sort) => setState(
                    () => _draft = (
                      genre: _draft.genre,
                      platform: _draft.platform,
                      sort: sort,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: () =>
                      setState(() => _draft = defaultExploreFilter),
                  child: const Text('Reset'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _draft),
                  child: const Text('Terapkan'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _group<T>(
    String title,
    List<T> choices,
    T value,
    String Function(T) label,
    ValueChanged<T> onChange,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            for (final option in choices)
              ChoiceChip(
                label: Text(label(option)),
                selected: value == option,
                onSelected: (_) => onChange(option),
              ),
          ],
        ),
      ],
    ),
  );
}
