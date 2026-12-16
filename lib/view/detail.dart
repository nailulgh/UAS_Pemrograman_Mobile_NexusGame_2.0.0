import 'package:material_ui/material_ui.dart';
import 'package:readmore/readmore.dart';

import '../core/app_theme.dart';
import '../model/detailgame.dart';
import '../model/game.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';
import '../viewmodel/library_viewmodel.dart';

class Detail extends StatefulWidget {
  const Detail({
    super.key,
    required this.gameTerpilih,
    required this.api,
    required this.library,
  });

  final int? gameTerpilih;
  final GameApiService api;
  final LibraryViewModel library;

  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  Future<DetailGame>? _request;

  @override
  void initState() {
    super.initState();
    final id = widget.gameTerpilih;
    if (id != null && id > 0) _request = widget.api.fetchDetail(id);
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
                              _request = widget.api.fetchDetail(
                                widget.gameTerpilih!,
                              );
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
            ],
          ),
        ),
      ],
    );
  }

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
