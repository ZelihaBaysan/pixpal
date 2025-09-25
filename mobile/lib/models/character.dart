class Character {
  final int id;
  final String name;
  final Map<String, dynamic> appearance;
  final Map<String, dynamic> personality;
  final Map<String, dynamic> stats;
  final int money;
  final double moodValence;
  final double moodArousal;
  final String? avatarUrl;
  final List<String>? expressionUrls;
  final String? spriteSheetUrl;
  final Map<String, dynamic>? spriteMeta;
  final String? persona;
  final String? style;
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
    required this.createdAt,
    required this.updatedAt,
    this.avatarUrl,
    this.expressionUrls,
    this.spriteSheetUrl,
    this.spriteMeta,
    this.persona,
    this.style,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    final mood = json['mood'] as Map<String, dynamic>? ?? const {};
    return Character(
      id: json['id'] as int,
      name: json['name'] as String,
      appearance: Map<String, dynamic>.from((json['appearance'] as Map? ) ?? const {}),
      personality: Map<String, dynamic>.from((json['personality'] as Map? ) ?? const {}),
      stats: Map<String, dynamic>.from((json['stats'] as Map? ) ?? const {}),
      money: (json['money'] as num?)?.toInt() ?? 0,
      moodValence: (mood['valence'] as num?)?.toDouble() ?? 0.0,
      moodArousal: (mood['arousal'] as num?)?.toDouble() ?? 0.0,
      avatarUrl: json['avatar_url'] as String? ?? json['portrait_main_url'] as String?,
      expressionUrls: (json['expression_urls'] as List?)?.map((e) => e.toString()).toList(),
      spriteSheetUrl: json['sprite_sheet_url'] as String? ?? json['pixel_sprite_url'] as String?,
      spriteMeta: json['sprite_meta'] as Map<String, dynamic>?,
      persona: json['persona'] as String?,
      style: json['style'] as String?,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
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
    String? avatarUrl,
    List<String>? expressionUrls,
    String? spriteSheetUrl,
    Map<String, dynamic>? spriteMeta,
    String? persona,
    String? style,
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
      avatarUrl: avatarUrl ?? this.avatarUrl,
      expressionUrls: expressionUrls ?? this.expressionUrls,
      spriteSheetUrl: spriteSheetUrl ?? this.spriteSheetUrl,
      spriteMeta: spriteMeta ?? this.spriteMeta,
      persona: persona ?? this.persona,
      style: style ?? this.style,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get currentExpressionUrl {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) return avatarUrl!;
    if (expressionUrls != null && expressionUrls!.isNotEmpty) {
      return expressionUrls!.first;
    }
    return '';
  }
}
