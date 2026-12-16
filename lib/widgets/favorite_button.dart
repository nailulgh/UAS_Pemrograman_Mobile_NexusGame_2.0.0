import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';
import '../viewmodel/library_viewmodel.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.game, this.library, {super.key});

  final Game game;
  final LibraryViewModel library;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      if (library.state == RestoreState.loading) {
        return const SizedBox.square(
          dimension: 48,
          child: Center(
            child: SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      }
      if (library.state != RestoreState.ready) {
        return const Tooltip(
          message: 'Penyimpanan favorit bermasalah. Buka Library untuk mencoba lagi.',
          child: SizedBox.square(
            dimension: 48,
            child: Icon(Icons.sync_problem),
          ),
        );
      }
      final saved = library.isFavorite(game.id);
      return IconButton(
        tooltip: saved ? 'Hapus dari favorit' : 'Tambahkan ke favorit',
        icon: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          color: saved ? brandSecondary : null,
        ),
        onPressed: library.busy
            ? null
            : () {
                _save(ScaffoldMessenger.of(context), remove: saved);
              },
      );
    },
  );

  Future<void> _save(
    ScaffoldMessengerState messenger, {
    required bool remove,
  }) async {
    final result = await (remove ? library.remove(game.id) : library.add(game));
    if (!messenger.mounted || result == SaveResult.unchanged) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          SaveResult.failed => 'Favorit gagal disimpan.',
          _ =>
            remove ? 'Game dihapus dari favorit.' : 'Game disimpan ke favorit.',
        }),
        action: result == SaveResult.failed
            ? SnackBarAction(
                label: 'Coba lagi',
                onPressed: () => _save(messenger, remove: remove),
              )
            : null,
      ),
    );
  }
}
