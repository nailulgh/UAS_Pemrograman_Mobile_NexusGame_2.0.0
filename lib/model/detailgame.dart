import 'package:json_annotation/json_annotation.dart';

import 'game.dart';

part 'detailgame.g.dart';

@JsonSerializable()
class MinimumSystemRequirements {
  @JsonKey(fromJson: _optionalText)
  final String? os;
  @JsonKey(fromJson: _optionalText)
  final String? processor;
  @JsonKey(fromJson: _optionalText)
  final String? memory;
  @JsonKey(fromJson: _optionalText)
  final String? graphics;
  @JsonKey(fromJson: _optionalText)
  final String? storage;

  MinimumSystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  factory MinimumSystemRequirements.fromJson(Map<String, dynamic> json) =>
      _$MinimumSystemRequirementsFromJson(json);
  Map<String, dynamic> toJson() => _$MinimumSystemRequirementsToJson(this);
}

@JsonSerializable()
class Screenshot {
  final int id;
  final String image;

  Screenshot({required this.id, required this.image});

  factory Screenshot.fromJson(Map<String, dynamic> json) =>
      _$ScreenshotFromJson(json);
  Map<String, dynamic> toJson() => _$ScreenshotToJson(this);
}

@JsonSerializable(explicitToJson: true)
class DetailGame {
  @JsonKey(fromJson: requireGameId)
  final int id;
  @JsonKey(fromJson: requireGameTitle)
  final String title;
  @JsonKey(fromJson: gameText)
  final String thumbnail;
  @JsonKey(fromJson: gameText)
  final String status;
  @JsonKey(name: 'short_description', fromJson: gameText)
  final String shortDescription;
  @JsonKey(fromJson: gameText)
  final String description;
  @JsonKey(name: 'game_url', fromJson: gameText)
  final String gameUrl;
  @JsonKey(fromJson: gameText)
  final String genre;
  @JsonKey(fromJson: gameText)
  final String platform;
  @JsonKey(fromJson: gameText)
  final String publisher;
  @JsonKey(fromJson: gameText)
  final String developer;
  @JsonKey(name: 'release_date', fromJson: gameText)
  final String releaseDate;
  @JsonKey(name: 'freetogame_profile_url', fromJson: gameText)
  final String freetogameProfileUrl;
  @JsonKey(name: 'minimum_system_requirements', fromJson: _requirements)
  final MinimumSystemRequirements? minimumSystemRequirements;
  @JsonKey(fromJson: _screenshots)
  final List<Screenshot> screenshots;

  DetailGame({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.freetogameProfileUrl,
    this.minimumSystemRequirements,
    required this.screenshots,
  });

  factory DetailGame.fromJson(Map<String, dynamic> json) =>
      _$DetailGameFromJson(json);
  Map<String, dynamic> toJson() => _$DetailGameToJson(this);

  Game toSummary() => Game(
    id: id,
    title: title,
    thumbnail: thumbnail,
    shortDescription: shortDescription,
    gameUrl: gameUrl,
    genre: genre,
    platform: platform,
    publisher: publisher,
    developer: developer,
    releaseDate: releaseDate,
    freetogameProfileUrl: freetogameProfileUrl,
  );
}

String? _optionalText(Object? value) => value is String ? value : null;

MinimumSystemRequirements? _requirements(Object? value) {
  if (value is! Map<String, dynamic> ||
      !value.values.any(
        (field) => field is String && field.trim().isNotEmpty,
      )) {
    return null;
  }
  return MinimumSystemRequirements.fromJson(value);
}

List<Screenshot> _screenshots(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value.whereType<Map<String, dynamic>>())
      if (item['id'] case final int id when id > 0)
        if (gameText(item['image']).trim().isNotEmpty)
          Screenshot.fromJson(item),
  ];
}
