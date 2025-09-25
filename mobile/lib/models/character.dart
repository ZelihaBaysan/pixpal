class Character {
  final int id;
  final String name;
  final Map<String, dynamic> appearance;
  final Map<String, dynamic> personality;
  final Map<String, dynamic> stats;
  final int money;
  final double moodValence;
  final double moodArousal;
  final String? portraitUrl;
  final Map<String, dynamic> expressions;
  final String? spriteSheetUrl;
  final Map<String, dynamic>? spriteMeta;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Character({
    required this.id,
    required this.name,
    required this.appearance,
    required this.personality,
    required this.stats,
    required this.money,
    required this.moodValence,
    required this.moodArousal,
    required this.expressions,
    required this.createdAt,
    required this.updatedAt,
    this.portraitUrl,
    this.spriteSheetUrl,
    this.spriteMeta,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int,
      name: json['name'] as String,
      appearance: Map<String, dynamic>.from(json['appearance'] as Map),
      personality: Map<String, dynamic>.from(json['personality'] as Map),
      stats: Map<String, dynamic>.from(json['stats'] as Map),
      money: json['money'] as int,
      moodValence: (json['mood']['valence'] as num).toDouble(),
      moodArousal: (json['mood']['arousal'] as num).toDouble(),
      portraitUrl: json['portrait_main_url'] as String?,
      expressions: Map<String, dynamic>.from(json['expressions'] as Map),
      spriteSheetUrl: json['pixel_sprite_url'] as String?,
      spriteMeta: json['sprite_meta'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Character copyWith({
    int? id,
    String? name,
    Map<String, dynamic>? appearance,
    Map<String, dynamic>? personality,
    Map<String, dynamic>? stats,
    int? money,
    double? moodValence,
    double? moodArousal,
    String? portraitUrl,
    Map<String, dynamic>? expressions,
    String? spriteSheetUrl,
    Map<String, dynamic>? spriteMeta,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      appearance: appearance ?? this.appearance,
      personality: personality ?? this.personality,
      stats: stats ?? this.stats,
      money: money ?? this.money,
      moodValence: moodValence ?? this.moodValence,
      moodArousal: moodArousal ?? this.moodArousal,
      portraitUrl: portraitUrl ?? this.portraitUrl,
      expressions: expressions ?? this.expressions,
      spriteSheetUrl: spriteSheetUrl ?? this.spriteSheetUrl,
      spriteMeta: spriteMeta ?? this.spriteMeta,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get currentExpressionUrl {
    return portraitUrl ?? expressions['neutral'] as String? ?? '';
  }
}
