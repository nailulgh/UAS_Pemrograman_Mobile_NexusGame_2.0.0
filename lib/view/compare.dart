import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/detailgame.dart';
import '../model/game.dart';
import '../util/comparison_parser.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../widgets/common.dart';
import 'game_picker.dart';

class ComparePage extends StatelessWidget {
  const ComparePage({super.key, required this.compare});

  final ComparisonViewModel compare;

  Future<void> _pick(BuildContext context, int index) async {
    final picked = await Navigator.of(context).pushNamed(
      '/compare/select',
      arguments: GamePickerArgs(
        slotLabel: index == 0 ? 'Slot A' : 'Slot B',
        excludedId: compare.excludedIdFor(index),
      ),
    );
    if (picked is Game) {
      compare.selectSlot(index, picked);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListenableBuilder(
      listenable: compare,
      builder: (context, _) {
        final slotA = compare.slotA;
        final slotB = compare.slotB;
        final hasAny = slotA.hasSelection || slotB.hasSelection;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Bandingkan Game',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        if (hasAny)
                          TextButton(
                            onPressed: compare.reset,
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _slotCard(context, 0, 'Slot A', slotA)),
                        const SizedBox(width: 10),
                        Expanded(child: _slotCard(context, 1, 'Slot B', slotB)),
                      ],
                    ),
                    if (!slotA.hasSelection && !slotB.hasSelection)
                      const PageMessage(
                        'Pilih dua game untuk membandingkan metadata dan spesifikasi minimum.',
                        icon: Icons.compare_arrows_rounded,
                      )
                    else if (!slotA.hasSelection || !slotB.hasSelection)
                      const PageMessage(
                        'Pilih satu game lagi untuk melihat perbandingan.',
                        icon: Icons.compare_arrows_rounded,
                      )
                    else if (compare.bothReady) ...[
                      const SizedBox(height: 16),
                      _comparisonBody(context, slotA.detail!, slotB.detail!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _slotCard(
    BuildContext context,
    int index,
    String label,
    CompareSlot slot,
  ) {
    final summary = slot.summary;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: summary == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: const TextStyle(color: brandSecondary)),
                  const SizedBox(height: 8),
                  const AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ColoredBox(
                      color: bgElevated,
                      child: Center(
                        child: Icon(
                          Icons.add_box_outlined,
                          color: textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: () => _pick(context, index),
                    child: const Text('Pilih Game'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: const TextStyle(color: brandSecondary)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => openDetail(context, summary.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: GameArtwork(summary.thumbnail),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          summary.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (slot.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (slot.error != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          slot.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                        TextButton(
                          onPressed: () => compare.retrySlot(index),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => _pick(context, index),
                        child: const Text('Ganti'),
                      ),
                      TextButton(
                        onPressed: () => compare.removeSlot(index),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _comparisonBody(BuildContext context, DetailGame a, DetailGame b) {
    final rawRamA = a.minimumSystemRequirements?.memory;
    final rawRamB = b.minimumSystemRequirements?.memory;
    final ramDiff = compareCapacities(
      parseCapacity(rawRamA, CapacityKind.memory),
      parseCapacity(rawRamB, CapacityKind.memory),
      a.title,
      b.title,
    );

    final rawStorageA = a.minimumSystemRequirements?.storage;
    final rawStorageB = b.minimumSystemRequirements?.storage;
    final storageDiff = compareCapacities(
      parseCapacity(rawStorageA, CapacityKind.storage),
      parseCapacity(rawStorageB, CapacityKind.storage),
      a.title,
      b.title,
    );

    final dateDiff = compareReleaseDates(
      a.releaseDate,
      b.releaseDate,
      a.title,
      b.title,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _attributeCard(
          context,
          title: 'RAM minimum',
          valueA: displayText(rawRamA),
          valueB: displayText(rawRamB),
          summary: ramDiff.summary,
          highlightFirst: ramDiff.direction == DiffDirection.firstLower,
          highlightSecond: ramDiff.direction == DiffDirection.secondLower,
        ),
        _attributeCard(
          context,
          title: 'Storage minimum',
          valueA: displayText(rawStorageA),
          valueB: displayText(rawStorageB),
          summary: storageDiff.summary,
          highlightFirst: storageDiff.direction == DiffDirection.firstLower,
          highlightSecond: storageDiff.direction == DiffDirection.secondLower,
        ),
        _attributeCard(
          context,
          title: 'Tanggal rilis',
          valueA: displayText(a.releaseDate),
          valueB: displayText(b.releaseDate),
          summary: dateDiff.summary,
        ),
        _attributeCard(
          context,
          title: 'Genre',
          valueA: displayText(a.genre),
          valueB: displayText(b.genre),
        ),
        _attributeCard(
          context,
          title: 'Platform',
          valueA: displayText(a.platform),
          valueB: displayText(b.platform),
        ),
        _attributeCard(
          context,
          title: 'Pengembang',
          valueA: displayText(a.developer),
          valueB: displayText(b.developer),
        ),
        _attributeCard(
          context,
          title: 'Penerbit',
          valueA: displayText(a.publisher),
          valueB: displayText(b.publisher),
        ),
        _attributeCard(
          context,
          title: 'Status',
          valueA: displayText(a.status),
          valueB: displayText(b.status),
        ),
        _attributeCard(
          context,
          title: 'OS minimum',
          valueA: displayText(a.minimumSystemRequirements?.os),
          valueB: displayText(b.minimumSystemRequirements?.os),
          summary: _rawComparisonSummary(
            a.minimumSystemRequirements?.os,
            b.minimumSystemRequirements?.os,
            'Teks asli dari API; tanpa penilaian kompatibilitas.',
          ),
        ),
        _attributeCard(
          context,
          title: 'Prosesor minimum',
          valueA: displayText(a.minimumSystemRequirements?.processor),
          valueB: displayText(b.minimumSystemRequirements?.processor),
          summary: _rawComparisonSummary(
            a.minimumSystemRequirements?.processor,
            b.minimumSystemRequirements?.processor,
            'Teks asli dari API; tanpa penilaian performa.',
          ),
        ),
        _attributeCard(
          context,
          title: 'Grafis minimum',
          valueA: displayText(a.minimumSystemRequirements?.graphics),
          valueB: displayText(b.minimumSystemRequirements?.graphics),
          summary: _rawComparisonSummary(
            a.minimumSystemRequirements?.graphics,
            b.minimumSystemRequirements?.graphics,
            'Teks asli dari API; tanpa penilaian performa.',
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Perbandingan berdasarkan spesifikasi minimum dari FreeToGame; bukan pengujian performa atau jaminan kompatibilitas perangkat.',
          style: TextStyle(color: textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  String _rawComparisonSummary(String? first, String? second, String fallback) {
    final missingFirst = first == null || first.trim().isEmpty;
    final missingSecond = second == null || second.trim().isEmpty;
    if (missingFirst || missingSecond) return 'Tidak dapat dibandingkan';
    return fallback;
  }

  Widget _attributeCard(
    BuildContext context, {
    required String title,
    required String valueA,
    required String valueB,
    String? summary,
    bool highlightFirst = false,
    bool highlightSecond = false,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: borderSubtle),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Slot A',
                      style: TextStyle(color: textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valueA,
                      style: TextStyle(
                        color: highlightFirst ? accentEmerald : textPrimary,
                        fontWeight: highlightFirst
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Slot B',
                      style: TextStyle(color: textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valueB,
                      style: TextStyle(
                        color: highlightSecond ? accentEmerald : textPrimary,
                        fontWeight: highlightSecond
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (summary != null) ...[
            const SizedBox(height: 8),
            Text(
              summary,
              style: const TextStyle(color: brandSecondary, fontSize: 13),
            ),
          ],
        ],
      ),
    ),
  );
}
