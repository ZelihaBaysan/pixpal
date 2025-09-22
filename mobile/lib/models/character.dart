class Character {
  final int id;
  final String name;
  final String persona;
  final String style;
  final DateTime createdAt;

  const Character({
    required this.id,
    required this.name,
    required this.persona,
    required this.style,
    required this.createdAt,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int,
      name: json['name'] as String,
      persona: json['persona'] as String,
      style: json['style'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'persona': persona,
      'style': style,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Character copyWith({
    int? id,
    String? name,
    String? persona,
    String? style,
    DateTime? createdAt,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      persona: persona ?? this.persona,
      style: style ?? this.style,
      createdAt: createdAt ?? this.createdAt,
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
