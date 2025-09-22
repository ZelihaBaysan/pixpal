class Character {
  final int id;
  final String name;
  final String persona;
  final String style;
  final DateTime createdAt;
  final String? avatarUrl;
  final List<String>? expressionUrls;
  final String? spriteSheetUrl;
  final Map<String, dynamic>? spriteMeta;

  const Character({
    required this.id,
    required this.name,
    required this.persona,
    required this.style,
    required this.createdAt,
    this.avatarUrl,
    this.expressionUrls,
    this.spriteSheetUrl,
    this.spriteMeta,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int,
      name: json['name'] as String,
      persona: json['persona'] as String,
      style: json['style'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      avatarUrl: json['avatar_url'] as String?,
      expressionUrls: (json['expression_urls'] as List?)?.map((e) => e as String).toList(),
      spriteSheetUrl: json['sprite_sheet_url'] as String?,
      spriteMeta: json['sprite_meta'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'persona': persona,
      'style': style,
      'created_at': createdAt.toIso8601String(),
      'avatar_url': avatarUrl,
      'expression_urls': expressionUrls,
      'sprite_sheet_url': spriteSheetUrl,
      'sprite_meta': spriteMeta,
    };
  }

  Character copyWith({
    int? id,
    String? name,
    String? persona,
    String? style,
    DateTime? createdAt,
    String? avatarUrl,
    List<String>? expressionUrls,
    String? spriteSheetUrl,
    Map<String, dynamic>? spriteMeta,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      persona: persona ?? this.persona,
      style: style ?? this.style,
      createdAt: createdAt ?? this.createdAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      expressionUrls: expressionUrls ?? this.expressionUrls,
      spriteSheetUrl: spriteSheetUrl ?? this.spriteSheetUrl,
      spriteMeta: spriteMeta ?? this.spriteMeta,
    );
  }

  String get personaDescription {
    switch (persona.toLowerCase()) {
      case 'friendly':
        return 'A warm, caring companion who loves to chat and support you';
      case 'playful':
        return 'An energetic, fun-loving friend who loves games and adventures';
      case 'caring':
        return 'A gentle, nurturing companion who always puts your wellbeing first';
      case 'energetic':
        return 'A high-energy, enthusiastic friend who\'s always ready for action';
      default:
        return 'A unique companion with their own special personality';
    }
  }

  String get styleDescription {
    switch (style.toLowerCase()) {
      case 'anime':
        return 'Japanese animation style with big eyes and expressive features';
      case 'realistic':
        return 'Photorealistic style that looks like a real person';
      case 'cartoon':
        return 'Western cartoon style with bold colors and simple shapes';
      case 'pixel_art':
        return 'Retro pixel art style with blocky, pixelated graphics';
      default:
        return 'A unique artistic style';
    }
  }
}
