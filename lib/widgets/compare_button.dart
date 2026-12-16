import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';
import '../viewmodel/comparison_viewmodel.dart';

Future<void> handleAddToCompare(
  BuildContext context,
  ComparisonViewModel compare,
  Game game,
  VoidCallback onOpenCompare,
) async {
  final status = compare.tryAdd(game);
  if (status == AddCompareStatus.slotsFull) {
    final slotA = compare.slotA.summary?.title ?? 'Slot A';
    final slotB = compare.slotB.summary?.title ?? 'Slot B';
    final choice = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Slot perbandingan penuh'),
        content: Text('Pilih slot yang ingin diganti dengan ${game.title}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            child: Text('Ganti Slot A ($slotA)'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 1),
            child: Text('Ganti Slot B ($slotB)'),
          ),
        ],
      ),
    );
    if (!context.mounted || choice == null) return;
    compare.selectSlot(choice, game);
    _showCompareSnackBar(
      context,
      '${game.title} mengisi Slot ${choice == 0 ? 'A' : 'B'}.',
      onOpenCompare,
    );
    return;
  }

  final message = switch (status) {
    AddCompareStatus.addedToA => 'Ditambahkan ke perbandingan (Slot A).',
    AddCompareStatus.addedToB => 'Ditambahkan ke perbandingan (Slot B).',
    AddCompareStatus.alreadySelected => 'Game sudah ada di perbandingan.',
    AddCompareStatus.slotsFull => '',
  };
  _showCompareSnackBar(context, message, onOpenCompare);
}

void _showCompareSnackBar(
  BuildContext context,
  String message,
  VoidCallback onOpenCompare,
) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(message),
          TextButton(
            onPressed: () {
              messenger.hideCurrentSnackBar();
              onOpenCompare();
            },
            child: const Text('Lihat perbandingan'),
          ),
        ],
      ),
    ),
  );
}

class CompareButton extends StatelessWidget {
  const CompareButton(
    this.game,
    this.compare, {
    super.key,
    required this.onOpenCompare,
  });

  final Game game;
  final ComparisonViewModel compare;
  final VoidCallback onOpenCompare;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: compare,
    builder: (context, _) {
      final selected = compare.contains(game.id);
      return IconButton(
        tooltip: 'Tambahkan ke perbandingan',
        onPressed: () =>
            handleAddToCompare(context, compare, game, onOpenCompare),
        icon: Icon(
          Icons.compare_arrows_rounded,
          color: selected ? brandSecondary : textSecondary,
        ),
      );
    },
  );
}
