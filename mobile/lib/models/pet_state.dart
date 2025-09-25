import 'mood.dart';

class PetState {
  final int characterId;
  final Bars bars;
  final Mood mood;

  const PetState({
    required this.characterId,
    required this.bars,
    required this.mood,
  });

  factory PetState.fromJson(Map<String, dynamic> json) {
    return PetState(
      characterId: json['character_id'] as int,
      bars: Bars.fromJson(json['bars'] as Map<String, dynamic>),
      mood: Mood.fromJson(json['mood'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'character_id': characterId,
      'bars': bars.toJson(),
      'mood': mood.toJson(),
    };
  }

  PetState copyWith({
    int? characterId,
    Bars? bars,
    Mood? mood,
  }) {
    return PetState(
      characterId: characterId ?? this.characterId,
      bars: bars ?? this.bars,
      mood: mood ?? this.mood,
    );
  }

  bool get isHungry => bars.hunger < 30;
  bool get isTired => bars.sleep < 30;
  bool get isDirty => bars.cleanliness < 30;
  bool get isSad => mood.valence < -0.2;
  bool get isHappy => mood.valence > 0.2;

  String get moodDescription => mood.description;
  String get moodEmoji => mood.emoji;

  String get statusMessage {
    if (bars.hunger < 10) return "Çok açım! Lütfen besle.";
    if (bars.sleep < 10) return "Aşırı yorgunum, biraz uyumalıyım.";
    if (bars.cleanliness < 10) return "Çok kirlendim, duş almam gerek.";
    if (isSad) return "Moralim düşük, biraz konuşmak iyi gelir.";
    if (isHappy) return "Harika hissediyorum, ne yapalım?";
    return "Buradayım, sohbet etmeye hazırım.";
  }
}
