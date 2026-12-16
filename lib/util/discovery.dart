import '../model/game.dart';

enum PlatformFilter {
  all('Semua platform'),
  pc('PC'),
  browser('Browser'),
  other('Lainnya / tidak diketahui');

  const PlatformFilter(this.label);
  final String label;
}

enum GameSort {
  source('Urutan API'),
  newest('Terbaru'),
  oldest('Terlama'),
  titleAsc('A–Z'),
  titleDesc('Z–A');

  const GameSort(this.label);
  final String label;
}

typedef ExploreFilter = ({
  String? genre,
  PlatformFilter platform,
  GameSort sort,
});

const ExploreFilter defaultExploreFilter = (
  genre: null,
  platform: PlatformFilter.all,
  sort: GameSort.source,
);

String _normalized(String value) => value.trim().toLowerCase();

final _pc = RegExp(r'\b(pc|windows)\b');
final _browser = RegExp(r'\b(web browser|browser)\b');
final _isoDate = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$');

Set<PlatformFilter> gamePlatforms(String raw) {
  final label = _normalized(raw);
  final pc = _pc.hasMatch(label);
  final browser = _browser.hasMatch(label);
  return {
    if (pc) PlatformFilter.pc,
    if (browser) PlatformFilter.browser,
    if (!pc && !browser) PlatformFilter.other,
  };
}

DateTime? parseReleaseDate(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.length != 10) return null;
  final match = _isoDate.firstMatch(trimmed);
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime.utc(year, month, day);
  if (year == 0 ||
      date.year != year ||
      date.month != month ||
      date.day != day) {
    return null;
  }
  return date;
}

List<String> gameGenres(List<Game> games) {
  final labels = <String, String>{};
  for (final game in games) {
    final label = game.genre.trim();
    if (label.isNotEmpty) labels.putIfAbsent(_normalized(label), () => label);
  }
  return labels.values.toList()
    ..sort((a, b) => _normalized(a).compareTo(_normalized(b)));
}

bool _sameGenre(Game game, String genre) =>
    _normalized(game.genre) == _normalized(genre);

int _titles(Game a, Game b) =>
    _normalized(a.title).compareTo(_normalized(b.title));
int _identity(Game a, Game b) {
  final title = _titles(a, b);
  return title == 0 ? a.id.compareTo(b.id) : title;
}

int _dates(Game a, Game b, {required bool latestFirst}) {
  final first = parseReleaseDate(a.releaseDate);
  final second = parseReleaseDate(b.releaseDate);
  if (first == null) return second == null ? 0 : 1;
  if (second == null) return -1;
  return latestFirst ? second.compareTo(first) : first.compareTo(second);
}

List<Game> discoverGames(List<Game> games, String query, ExploreFilter filter) {
  final result = games.where((game) {
    return game.matchesQuery(query) &&
        (filter.genre == null || _sameGenre(game, filter.genre!)) &&
        (filter.platform == PlatformFilter.all ||
            gamePlatforms(game.platform).contains(filter.platform));
  }).toList();
  if (filter.sort == GameSort.source) return result;
  result.sort((a, b) {
    final primary = switch (filter.sort) {
      GameSort.newest => _dates(a, b, latestFirst: true),
      GameSort.oldest => _dates(a, b, latestFirst: false),
      GameSort.titleAsc => _titles(a, b),
      GameSort.titleDesc => _titles(b, a),
      GameSort.source => 0,
    };
    return primary != 0 ? primary : _identity(a, b);
  });
  return result;
}

List<Game> similarGames(Game active, List<Game> catalog) {
  if (active.genre.trim().isEmpty) return const [];
  final platforms = gamePlatforms(active.platform)
    ..remove(PlatformFilter.other);
  final ids = {active.id};
  final candidates = catalog.where((game) {
    return game.id > 0 &&
        game.title.trim().isNotEmpty &&
        _sameGenre(game, active.genre) &&
        ids.add(game.id);
  }).toList();
  bool overlaps(Game game) =>
      gamePlatforms(game.platform).any(platforms.contains);
  candidates.sort((a, b) {
    final platformOrder = (overlaps(b) ? 1 : 0) - (overlaps(a) ? 1 : 0);
    if (platformOrder != 0) return platformOrder;
    final dates = _dates(a, b, latestFirst: true);
    return dates == 0 ? _identity(a, b) : dates;
  });
  return candidates.take(6).toList();
}
