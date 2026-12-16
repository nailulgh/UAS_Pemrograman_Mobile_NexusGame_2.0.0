import 'discovery.dart';

enum CapacityKind { memory, storage }

enum ParseStatus { valid, missing, unparseable }

class CapacityValue {
  const CapacityValue({
    required this.status,
    required this.raw,
    this.megabytes,
    this.unit,
  });

  final ParseStatus status;
  final String raw;
  final double? megabytes;
  final String? unit;

  bool get isValid => status == ParseStatus.valid && megabytes != null;
}

enum DiffDirection { equal, firstLower, secondLower, incomparable }

class CapacityDiff {
  const CapacityDiff({
    required this.direction,
    required this.summary,
    this.diffMb,
    this.crossUnit = false,
  });

  final DiffDirection direction;
  final double? diffMb;
  final bool crossUnit;
  final String summary;
}

class ReleaseDateDiff {
  const ReleaseDateDiff({required this.summary, this.daysDifference});

  final String summary;
  final int? daysDifference;
}

const _missingTokens = {'', '-', 'n/a', 'na', 'none', 'tbd', 'unknown'};

final _memoryPattern = RegExp(
  r'^(\d+(?:\.\d+)?)\s*(mb|gb|tb)(?:\s+(?:ram|memory|system memory))?\.?$',
  caseSensitive: false,
);

final _storagePattern = RegExp(
  r'^(\d+(?:\.\d+)?)\s*(mb|gb|tb)(?:\s+(?:available hard disk space|available space|free space|hard disk space|disk space|hdd|ssd|storage|space))?\.?$',
  caseSensitive: false,
);

CapacityValue parseCapacity(String? raw, CapacityKind kind) {
  final source = raw ?? '';
  final trimmed = source.trim();
  if (_missingTokens.contains(trimmed.toLowerCase())) {
    return CapacityValue(status: ParseStatus.missing, raw: source);
  }
  final pattern = kind == CapacityKind.memory
      ? _memoryPattern
      : _storagePattern;
  final match = pattern.firstMatch(trimmed);
  if (match == null) {
    return CapacityValue(status: ParseStatus.unparseable, raw: source);
  }
  final number = double.tryParse(match[1]!);
  if (number == null || !number.isFinite || number <= 0) {
    return CapacityValue(status: ParseStatus.unparseable, raw: source);
  }
  final unit = match[2]!.toUpperCase();
  final multiplier = switch (unit) {
    'MB' => 1.0,
    'GB' => 1000.0,
    'TB' => 1000000.0,
    _ => 0.0,
  };
  final mb = number * multiplier;
  if (!mb.isFinite || mb <= 0 || mb > 1e12) {
    return CapacityValue(status: ParseStatus.unparseable, raw: source);
  }
  return CapacityValue(
    status: ParseStatus.valid,
    raw: source,
    megabytes: mb,
    unit: unit,
  );
}

String _formatNumber(double value) {
  final fixed = value.toStringAsFixed(2);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

String _formatDiffMb(double diffMb) {
  if (diffMb >= 1000) return '${_formatNumber(diffMb / 1000)} GB';
  if (diffMb < 1) return 'kurang dari 1 MB';
  return '${_formatNumber(diffMb)} MB';
}

CapacityDiff compareCapacities(
  CapacityValue a,
  CapacityValue b,
  String nameA,
  String nameB,
) {
  if (!a.isValid || !b.isValid) {
    return const CapacityDiff(
      direction: DiffDirection.incomparable,
      summary: 'Tidak dapat dibandingkan',
    );
  }
  final valA = a.megabytes!;
  final valB = b.megabytes!;
  final diff = (valA - valB).abs();
  final crossUnit = a.unit != b.unit;
  final suffix = crossUnit ? ' (perkiraan berdasarkan data API)' : '';
  if (diff < 1e-9) {
    return CapacityDiff(
      direction: DiffDirection.equal,
      diffMb: 0,
      crossUnit: crossUnit,
      summary: 'Setara$suffix',
    );
  }
  final firstLower = valA < valB;
  final lowerName = firstLower ? nameA : nameB;
  final formatted = _formatDiffMb(diff);
  return CapacityDiff(
    direction: firstLower
        ? DiffDirection.firstLower
        : DiffDirection.secondLower,
    diffMb: diff,
    crossUnit: crossUnit,
    summary: '$lowerName membutuhkan $formatted lebih sedikit$suffix',
  );
}

ReleaseDateDiff compareReleaseDates(
  String? rawA,
  String? rawB,
  String nameA,
  String nameB,
) {
  final dateA = parseReleaseDate(rawA?.trim());
  final dateB = parseReleaseDate(rawB?.trim());
  if (dateA == null || dateB == null) {
    return const ReleaseDateDiff(summary: 'Tidak dapat dibandingkan');
  }
  if (dateA.isAtSameMomentAs(dateB)) {
    return const ReleaseDateDiff(
      summary: 'Tanggal rilis sama',
      daysDifference: 0,
    );
  }
  final days = dateA.difference(dateB).inDays.abs();
  final newerName = dateA.isAfter(dateB) ? nameA : nameB;
  return ReleaseDateDiff(
    summary: '$newerName dirilis lebih baru ($days hari)',
    daysDifference: days,
  );
}
