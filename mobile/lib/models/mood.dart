class Mood {
  final double valence;
  final double arousal;

  const Mood({required this.valence, required this.arousal});

  factory Mood.fromJson(Map<String, dynamic> json) {
    return Mood(
      valence: (json['valence'] as num?)?.toDouble() ?? 0.0,
      arousal: (json['arousal'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'valence': valence,
      'arousal': arousal,
    };
  }

  String get emoji {
    if (valence >= 0.4) return '😊';
    if (valence >= 0.0) return '🙂';
    if (valence >= -0.4) return '😔';
    return '😢';
  }

  String get description {
    if (valence >= 0.4) return 'Mutlu';
    if (valence >= 0.0) return 'Denge';
    if (valence >= -0.4) return 'Üzgün';
    return 'Kırgın';
  }
}

class Bars {
  final int hunger;
  final int sleep;
  final int cleanliness;
  final int mood;
  final int money;

  const Bars({
    required this.hunger,
    required this.sleep,
    required this.cleanliness,
    required this.mood,
    required this.money,
  });

  factory Bars.fromJson(Map<String, dynamic> json) {
    return Bars(
      hunger: (json['hunger'] as num?)?.toInt() ?? 50,
      sleep: (json['sleep'] as num?)?.toInt() ?? 50,
      cleanliness: (json['cleanliness'] as num?)?.toInt() ?? 50,
      mood: (json['mood'] as num?)?.toInt() ?? 50,
      money: (json['money'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hunger': hunger,
      'sleep': sleep,
      'cleanliness': cleanliness,
      'mood': mood,
      'money': money,
    };
  }
}


