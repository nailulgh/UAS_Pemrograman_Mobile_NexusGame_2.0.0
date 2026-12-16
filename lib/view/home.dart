import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';
import '../viewmodel/catalog_viewmodel.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/compare_button.dart';
import '../widgets/favorite_button.dart';
import '../viewmodel/library_viewmodel.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.catalog,
    required this.library,
    required this.compare,
    required this.onExplore,
    required this.onOpenCompare,
  });

  final CatalogViewModel catalog;
  final LibraryViewModel library;
  final ComparisonViewModel compare;
  final VoidCallback onExplore;
  final VoidCallback onOpenCompare;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  String? _genre;

  static const _categories = [
    ('Semua', null, Icons.grid_view_rounded),
    ('Menembak', 'Shooter', Icons.gps_fixed_rounded),
    ('MMORPG', 'MMORPG', Icons.shield_rounded),
    ('Strategi', 'Strategy', Icons.extension_rounded),
    ('MOBA', 'MOBA', Icons.flash_on_rounded),
    ('Balap', 'Racing', Icons.directions_car_filled_rounded),
    ('Olahraga', 'Sports', Icons.sports_soccer_rounded),
  ];

  void _update(VoidCallback change) {
    setState(change);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListenableBuilder(
      listenable: widget.catalog,
      builder: (context, child) {
        final catalog = widget.catalog;
        final games = catalog.games ?? const <Game>[];
        final filtered = games.where((game) {
          return (_genre == null ||
                  game.genre.toLowerCase().contains(_genre!.toLowerCase())) &&
              game.matchesQuery(_search.text);
        }).toList();
        final showFeatured = _search.text.trim().isEmpty && _genre == null;
        return CustomScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _header()),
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
              if (showFeatured)
                SliverToBoxAdapter(child: _featured(games.take(6).toList())),
              SliverToBoxAdapter(
                child: _section('Katalog Game', '${filtered.length} hasil'),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: PageMessage(
                    'Tidak ada game yang cocok.',
                    icon: Icons.search_off,
                    action: 'Bersihkan filter',
                    onAction: () => _update(() {
                      _search.clear();
                      _genre = null;
                    }),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final game = filtered[index];
                    return GameCard(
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
                      caption: game.releaseDate.trim().isEmpty
                          ? null
                          : game.releaseDate,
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

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NexusGame Store · FreeToGame',
                        style: TextStyle(
                          color: brandSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Selamat Datang',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [brandPrimary, Color(0xFF4F46E5)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  child: SizedBox.square(
                    dimension: 46,
                    child: Icon(
                      Icons.sports_esports_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GameSearch(
              controller: _search,
              label: 'Cari game',
              onChanged: (_) => _update(() {}),
            ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextButton.icon(
            onPressed: widget.onExplore,
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Jelajahi'),
          ),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            for (final (label, genre, icon) in _categories)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  labelStyle: TextStyle(
                    color: _genre == genre ? Colors.white : textPrimary,
                  ),
                  avatar: Icon(
                    icon,
                    size: 18,
                    color: _genre == genre ? Colors.white : brandSecondary,
                  ),
                  side: BorderSide(
                    color: _genre == genre ? brandSecondary : borderSubtle,
                  ),
                  showCheckmark: false,
                  selected: _genre == genre,
                  onSelected: (_) => _update(() => _genre = genre),
                  selectedColor: brandPrimary,
                  backgroundColor: bgSurface,
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _section(String title, [String? count]) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    child: Wrap(
      spacing: 12,
      runSpacing: 4,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (count != null)
          Text(count, style: const TextStyle(color: brandSecondary)),
      ],
    ),
  );

  Widget _featured(List<Game> games) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _section('Game Unggulan'),
      SizedBox(
        height: 120 + MediaQuery.textScalerOf(context).scale(46),
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: games.length,
          separatorBuilder: (context, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final game = games[index];
            return SizedBox(
              width: 232,
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GameArtwork(game.thumbnail),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => openDetail(context, game.id),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  displayText(game.genre),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: bgPrimary.withValues(alpha: .88),
                        shape: const CircleBorder(),
                        child: FavoriteButton(game, widget.library),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
    ],
  );
}
