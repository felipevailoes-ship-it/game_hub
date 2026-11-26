import 'game_model.dart';

class SystemRequirements {
  final String? os, processor, memory, graphics, storage;

  const SystemRequirements({this.os, this.processor, this.memory, this.graphics, this.storage});

  factory SystemRequirements.fromJson(Map<String, dynamic> json) => SystemRequirements(
    os: json['os']?.toString(),
    processor: json['processor']?.toString(),
    memory: json['memory']?.toString(),
    graphics: json['graphics']?.toString(),
    storage: json['storage']?.toString(),
  );

  /// campos preenchidos prontos para exibir.
  Map<String, String> get entries {
    final all = {
      'Sistema': os,
      'Processador': processor,
      'Memória': memory,
      'Placa de vídeo': graphics,
      'Armazenamento': storage,
    };
    return {
      for (final e in all.entries)
        if (e.value != null && e.value!.trim().isNotEmpty) e.key: e.value!,
    };
  }
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String description;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String gameUrl;
  final SystemRequirements? minimumSystemRequirements;
  final List<String> screenshots;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.gameUrl,
    this.minimumSystemRequirements,
    this.screenshots = const [],
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    final req = json['minimum_system_requirements'];
    final shots = json['screenshots'];
    return GameDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '',
      publisher: json['publisher']?.toString() ?? '',
      developer: json['developer']?.toString() ?? '',
      releaseDate: json['release_date']?.toString() ?? '',
      gameUrl: json['game_url']?.toString() ?? '',
      minimumSystemRequirements:
      req is Map ? SystemRequirements.fromJson(Map<String, dynamic>.from(req)) : null,
      screenshots: shots is List
          ? shots.map((s) => (s as Map)['image']?.toString() ?? '').where((s) => s.isNotEmpty).toList()
          : [],
    );
  }

  GameModel toGameModel() => GameModel(
    id: id,
    title: title,
    thumbnail: thumbnail,
    genre: genre,
    platform: platform,
    releaseDate: releaseDate,
  );
}