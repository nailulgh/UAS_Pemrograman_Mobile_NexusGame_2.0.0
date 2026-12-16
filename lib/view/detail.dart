import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:readmore/readmore.dart';

import '../core/app_theme.dart';
import '../model/detailgame.dart';
import '../model/game.dart';
import '../service/url_opener.dart';
import '../util/discovery.dart';
import '../viewmodel/catalog_viewmodel.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/common.dart';
import '../widgets/compare_button.dart';
import '../widgets/favorite_button.dart';
import '../viewmodel/library_viewmodel.dart';

class Detail extends StatefulWidget {
  const Detail({
    super.key,
    required this.gameTerpilih,
    required this.api,
    required this.library,
    required this.history,
    required this.catalog,
    required this.compare,
    required this.onOpenCompare,
    required this.urlOpener,
  });

  final int? gameTerpilih;
  final GameApiService api;
  final LibraryViewModel library;
  final LibraryViewModel history;
  final CatalogViewModel catalog;
  final ComparisonViewModel compare;
  final VoidCallback onOpenCompare;
  final UrlOpener urlOpener;

  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  Future<DetailGame>? _request;

  @override
  void initState() {
    super.initState();
    final id = widget.gameTerpilih;
    if (id != null && id > 0) _request = _loadDetail(id);
  }

  Future<DetailGame> _loadDetail(int id) async {
    final game = await widget.api.fetchDetail(id);
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      unawaited(_recordVisit(game.toSummary()));
    }
    return game;
  }

  Future<void> _recordVisit(Game game) async {
    final history = widget.history;
    await history.restore();
    if (!mounted) return;
    final result = await history.add(game);
    if (!mounted ||
        result != SaveResult.failed ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Kunjungan gagal dicatat.'),
        action: SnackBarAction(
          label: 'Coba lagi',
          onPressed: () => _recordVisit(game),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<DetailGame>(
    future: _request,
    builder: (context, snapshot) {
      final game = snapshot.connectionState == ConnectionState.done
          ? snapshot.data
          : null;
      return Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: const Text('Detail Game'),
          actions: [
            if (game != null) FavoriteButton(game.toSummary(), widget.library),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: game != null
                ? _content(game)
                : SizedBox(
                    width: double.infinity,
                    child: _request == null
                        ? const PageMessage(
                            'ID game tidak valid.',
                            icon: Icons.error_outline,
                          )
                        : snapshot.connectionState == ConnectionState.waiting
                        ? const PageMessage(
                            'Memuat detail game…',
                            loading: true,
                          )
                        : PageMessage(
                            apiMessage(snapshot.error),
                            icon: Icons.cloud_off_outlined,
                            action: 'Coba lagi',
                            onAction: () => setState(() {
                              _request = _loadDetail(widget.gameTerpilih!);
                            }),
                          ),
                  ),
          ),
        ),
      );
    },
  );

  Widget _content(DetailGame game) {
    final statusColor = game.status.trim().toLowerCase() == 'live'
        ? accentEmerald
        : textSecondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(22),
          ),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GameArtwork(game.thumbnail),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, bgPrimary],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                game.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _badge(displayText(game.genre), brandSecondary),
                  _badge(displayText(game.platform), brandSecondary),
                  _badge('Status: ${displayText(game.status)}', statusColor),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final items = [
                    _meta('Pengembang', game.developer),
                    _meta('Penerbit', game.publisher),
                    _meta('Tanggal rilis', game.releaseDate),
                  ];
                  if (constraints.maxWidth <
                      MediaQuery.textScalerOf(context).scale(305)) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items,
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final item in items) Expanded(child: item)],
                  );
                },
              ),
              const SizedBox(height: 16),
              _website(game),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: ListenableBuilder(
                  listenable: widget.compare,
                  builder: (context, _) {
                    final selected = widget.compare.contains(game.id);
                    return OutlinedButton.icon(
                      onPressed: () => handleAddToCompare(
                        context,
                        widget.compare,
                        game.toSummary(),
                        widget.onOpenCompare,
                      ),
                      icon: Icon(
                        Icons.compare_arrows_rounded,
                        color: selected ? brandSecondary : null,
                      ),
                      label: Text(
                        selected
                            ? 'Sudah di perbandingan'
                            : 'Tambah ke perbandingan',
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              _panel(
                'Deskripsi Game',
                ReadMoreText(
                  displayText(
                    game.description.trim().isEmpty
                        ? game.shortDescription
                        : game.description,
                  ),
                  trimLines: 4,
                  trimMode: TrimMode.Line,
                  trimCollapsedText: '  Selengkapnya',
                  trimExpandedText: '  Ringkas',
                  colorClickableText: accentAmber,
                  moreStyle: const TextStyle(
                    color: accentAmber,
                    fontWeight: FontWeight.w600,
                  ),
                  lessStyle: const TextStyle(
                    color: accentAmber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _panel(
                'Spesifikasi minimum',
                _specs(game.minimumSystemRequirements),
              ),
              const SizedBox(height: 16),
              Text(
                'Tangkapan layar',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (game.screenshots.isEmpty)
                const Text(
                  'Tangkapan layar tidak tersedia.',
                  style: TextStyle(color: textSecondary),
                )
              else
                SizedBox(
                  height: 144,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: game.screenshots.length,
                    separatorBuilder: (_, index) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => SizedBox(
                      width: 256,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: GameArtwork(game.screenshots[index].image),
                      ),
                    ),
                  ),
                ),
              _recommendations(game.toSummary()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _website(DetailGame game) => ListenableBuilder(
    listenable: widget.catalog,
    builder: (context, _) {
      var source = game.gameUrl;
      if (source.trim().isEmpty) {
        for (final entry in widget.catalog.games ?? const <Game>[]) {
          if (entry.id == game.id) {
            source = entry.gameUrl;
            break;
          }
        }
      }
      final uri = validGameWebsite(source);
      if (uri == null) {
        return const Text(
          'Website game tidak tersedia.',
          style: TextStyle(color: textSecondary),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: () => _launch(source),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Website game'),
          ),
          Text(uri.host, style: const TextStyle(color: textSecondary)),
        ],
      );
    },
  );

  Future<void> _launch(String source) async {
    final uri = validGameWebsite(source);
    var opened = false;
    try {
      if (uri != null) opened = await widget.urlOpener(uri);
    } catch (_) {
      opened = false;
    }
    if (!mounted || opened) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Website game gagal dibuka.')));
  }

  Widget _recommendations(Game current) => ListenableBuilder(
    listenable: widget.catalog,
    builder: (context, _) {
      if (current.genre.trim().isEmpty) return const SizedBox.shrink();
      final catalog = widget.catalog;
      final games = similarGames(current, catalog.games ?? const []);
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Game Serupa', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (catalog.loading)
              const PageMessage('Memuat katalog game…', loading: true)
            else if (catalog.error != null)
              PageMessage(
                catalog.error!,
                action: 'Coba lagi',
                onAction: catalog.load,
              )
            else if (games.isEmpty)
              const Text(
                'Belum ada game serupa dari katalog.',
                style: TextStyle(color: textSecondary),
              )
            else
              for (final game in games)
                GameCard(
                  game,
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
                ),
          ],
        ),
      );
    },
  );

  Widget _badge(String text, Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: bgElevated,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(text, style: TextStyle(color: color)),
    ),
  );

  Widget _meta(String label, String value) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: brandSecondary)),
          Text(displayText(value)),
        ],
      ),
    ),
  );

  Widget _panel(String title, Widget body) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          body,
        ],
      ),
    ),
  );

  Widget _specs(MinimumSystemRequirements? specs) {
    if (specs == null) {
      return const Text('Spesifikasi minimum tidak tersedia dari sumber data.');
    }
    final rows = {
      'OS': specs.os,
      'Prosesor': specs.processor,
      'RAM': specs.memory,
      'Grafis': specs.graphics,
      'Penyimpanan': specs.storage,
    };
    return Column(
      children: [
        for (final row in rows.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    row.key,
                    style: const TextStyle(color: textSecondary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: Text(displayText(row.value))),
              ],
            ),
          ),
      ],
    );
  }
}
