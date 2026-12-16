import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';
import '../viewmodel/catalog_viewmodel.dart';
import '../widgets/common.dart';

class GamePickerArgs {
  const GamePickerArgs({required this.slotLabel, this.excludedId});

  final String slotLabel;
  final int? excludedId;
}

class GamePickerPage extends StatefulWidget {
  const GamePickerPage({
    super.key,
    required this.catalog,
    required this.slotLabel,
    this.excludedId,
  });

  final CatalogViewModel catalog;
  final String slotLabel;
  final int? excludedId;

  @override
  State<GamePickerPage> createState() => _GamePickerPageState();
}

class _GamePickerPageState extends State<GamePickerPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const BackButton(),
      title: Text('Pilih ${widget.slotLabel}'),
    ),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: widget.catalog,
        builder: (context, _) {
          final catalog = widget.catalog;
          final games = catalog.games ?? const <Game>[];
          final filtered = games
              .where((game) => game.matchesQuery(_search.text))
              .toList();
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: GameSearch(
                    controller: _search,
                    label: 'Cari game untuk dibandingkan',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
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
              else if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: PageMessage(
                    'Tidak ada game yang cocok.',
                    icon: Icons.search_off,
                    action: 'Hapus pencarian',
                    onAction: () => setState(_search.clear),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  sliver: SliverList.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final game = filtered[index];
                      final excluded = game.id == widget.excludedId;
                      void selectGame() {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.of(context).pop(game);
                      }

                      return Opacity(
                        opacity: excluded ? 0.5 : 1,
                        child: GameCard(
                          game,
                          key: ValueKey(game.id),
                          enabled: !excluded,
                          caption: excluded
                              ? 'Sudah dipilih di slot lain'
                              : null,
                          onOpen: excluded ? null : selectGame,
                          actions: excluded
                              ? const Tooltip(
                                  message: 'Sudah dipilih di slot lain',
                                  child: SizedBox.square(
                                    dimension: 48,
                                    child: Icon(
                                      Icons.block,
                                      color: textSecondary,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  tooltip: 'Pilih ${game.title}',
                                  onPressed: selectGame,
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: brandSecondary,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
