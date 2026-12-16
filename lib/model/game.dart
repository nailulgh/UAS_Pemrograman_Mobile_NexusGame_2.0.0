int requireGameId(Object? value) {
  if (value is! int || value <= 0) {
    throw const FormatException('ID game tidak valid');
  }
  return value;
}

String requireGameTitle(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Judul game tidak valid');
  }
  return value;
}

String gameText(Object? value) => value is String ? value : '';
String displayText(String? value) =>
    value == null || value.trim().isEmpty ? 'Tidak tersedia' : value.trim();

class Game {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String freetogameProfileUrl;

  const Game({
    required this.id,
    required this.title,
    this.thumbnail = '',
    this.shortDescription = '',
    this.gameUrl = '',
    this.genre = '',
    this.platform = '',
    this.publisher = '',
    this.developer = '',
    this.releaseDate = '',
    this.freetogameProfileUrl = '',
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: requireGameId(json['id']),
    title: requireGameTitle(json['title']),
    thumbnail: gameText(json['thumbnail']),
    shortDescription: gameText(json['short_description']),
    gameUrl: gameText(json['game_url']),
    genre: gameText(json['genre']),
    platform: gameText(json['platform']),
    publisher: gameText(json['publisher']),
    developer: gameText(json['developer']),
    releaseDate: gameText(json['release_date']),
    freetogameProfileUrl: gameText(json['freetogame_profile_url']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'thumbnail': thumbnail,
    'short_description': shortDescription,
    'game_url': gameUrl,
    'genre': genre,
    'platform': platform,
    'publisher': publisher,
    'developer': developer,
    'release_date': releaseDate,
    'freetogame_profile_url': freetogameProfileUrl,
  };

  bool matchesQuery(String query) {
    final term = query.trim().toLowerCase();
    return [
      title,
      genre,
      developer,
    ].any((value) => value.toLowerCase().contains(term));
  }
}
