// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'detailgame.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MinimumSystemRequirements _$MinimumSystemRequirementsFromJson(
  Map<String, dynamic> json,
) => MinimumSystemRequirements(
  os: _optionalText(json['os']),
  processor: _optionalText(json['processor']),
  memory: _optionalText(json['memory']),
  graphics: _optionalText(json['graphics']),
  storage: _optionalText(json['storage']),
);

Map<String, dynamic> _$MinimumSystemRequirementsToJson(
  MinimumSystemRequirements instance,
) => <String, dynamic>{
  'os': instance.os,
  'processor': instance.processor,
  'memory': instance.memory,
  'graphics': instance.graphics,
  'storage': instance.storage,
};

Screenshot _$ScreenshotFromJson(Map<String, dynamic> json) =>
    Screenshot(id: (json['id'] as num).toInt(), image: json['image'] as String);

Map<String, dynamic> _$ScreenshotToJson(Screenshot instance) =>
    <String, dynamic>{'id': instance.id, 'image': instance.image};

DetailGame _$DetailGameFromJson(Map<String, dynamic> json) => DetailGame(
  id: requireGameId(json['id']),
  title: requireGameTitle(json['title']),
  thumbnail: gameText(json['thumbnail']),
  status: gameText(json['status']),
  shortDescription: gameText(json['short_description']),
  description: gameText(json['description']),
  gameUrl: gameText(json['game_url']),
  genre: gameText(json['genre']),
  platform: gameText(json['platform']),
  publisher: gameText(json['publisher']),
  developer: gameText(json['developer']),
  releaseDate: gameText(json['release_date']),
  freetogameProfileUrl: gameText(json['freetogame_profile_url']),
  minimumSystemRequirements: _requirements(json['minimum_system_requirements']),
  screenshots: _screenshots(json['screenshots']),
);

Map<String, dynamic> _$DetailGameToJson(
  DetailGame instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'thumbnail': instance.thumbnail,
  'status': instance.status,
  'short_description': instance.shortDescription,
  'description': instance.description,
  'game_url': instance.gameUrl,
  'genre': instance.genre,
  'platform': instance.platform,
  'publisher': instance.publisher,
  'developer': instance.developer,
  'release_date': instance.releaseDate,
  'freetogame_profile_url': instance.freetogameProfileUrl,
  'minimum_system_requirements': instance.minimumSystemRequirements?.toJson(),
  'screenshots': instance.screenshots.map((e) => e.toJson()).toList(),
};
