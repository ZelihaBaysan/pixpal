class PetState {
  final int characterId;
  final int hunger;        // 0-100 (100 = full, 0 = starving)
  final int sleep;         // 0-100 (100 = well rested, 0 = exhausted)
  final int hygiene;       // 0-100 (100 = clean, 0 = dirty)
  final int mood;          // -50 to +50 (-50 = very sad, +50 = very happy)
  final int money;         // 0+ (earned from games)
  final String? currentRoom; // "bedroom", "kitchen", "bathroom", "chat"
  final DateTime lastFed;
  final DateTime lastSlept;
  final DateTime lastShowered;

  const PetState({
    required this.characterId,
    required this.hunger,
    required this.sleep,
    required this.hygiene,
    required this.mood,
    required this.money,
    this.currentRoom = "chat",
    required this.lastFed,
    required this.lastSlept,
    required this.lastShowered,
  });

  factory PetState.fromJson(Map<String, dynamic> json) {
    return PetState(
      characterId: json['character_id'] as int,
      hunger: json['hunger'] as int,
      sleep: json['sleep'] as int,
      hygiene: json['hygiene'] as int,
      mood: json['mood'] as int,
      money: json['money'] as int,
      currentRoom: json['current_room'] as String?,
      lastFed: DateTime.parse(json['last_fed'] as String),
      lastSlept: DateTime.parse(json['last_slept'] as String),
      lastShowered: DateTime.parse(json['last_showered'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'character_id': characterId,
      'hunger': hunger,
      'sleep': sleep,
      'hygiene': hygiene,
      'mood': mood,
      'money': money,
      'current_room': currentRoom,
      'last_fed': lastFed.toIso8601String(),
      'last_slept': lastSlept.toIso8601String(),
      'last_showered': lastShowered.toIso8601String(),
    };
  }

  PetState copyWith({
    int? characterId,
    int? hunger,
    int? sleep,
    int? hygiene,
    int? mood,
    int? money,
    String? currentRoom,
    DateTime? lastFed,
    DateTime? lastSlept,
    DateTime? lastShowered,
  }) {
    return PetState(
      characterId: characterId ?? this.characterId,
      hunger: hunger ?? this.hunger,
      sleep: sleep ?? this.sleep,
      hygiene: hygiene ?? this.hygiene,
      mood: mood ?? this.mood,
      money: money ?? this.money,
      currentRoom: currentRoom ?? this.currentRoom,
      lastFed: lastFed ?? this.lastFed,
      lastSlept: lastSlept ?? this.lastSlept,
      lastShowered: lastShowered ?? this.lastShowered,
    );
  }

  // Status checks
  bool get isHungry => hunger < 30;
  bool get isStarving => hunger < 10;
  bool get isTired => sleep < 30;
  bool get isExhausted => sleep < 10;
  bool get isDirty => hygiene < 30;
  bool get isVeryDirty => hygiene < 10;
  bool get isSad => mood < -20;
  bool get isHappy => mood > 20;

  // Get mood description
  String get moodDescription {
    if (mood >= 40) return "Ecstatic";
    if (mood >= 20) return "Happy";
    if (mood >= 0) return "Content";
    if (mood >= -20) return "Neutral";
    if (mood >= -40) return "Sad";
    return "Miserable";
  }

  // Get mood emoji
  String get moodEmoji {
    if (mood >= 40) return "😍";
    if (mood >= 20) return "😊";
    if (mood >= 0) return "😐";
    if (mood >= -20) return "😔";
    if (mood >= -40) return "😢";
    return "😭";
  }

  // Get pet status message
  String get statusMessage {
    if (isStarving) return "I'm starving! Feed me please! 😭";
    if (isExhausted) return "I'm so tired... Let me sleep! 😴";
    if (isVeryDirty) return "I need a shower! I'm so dirty! 🛁";
    if (isHungry) return "I'm getting hungry... 🍕";
    if (isTired) return "I could use some rest... 😴";
    if (isDirty) return "I should take a shower... 🛁";
    if (isSad) return "I'm feeling a bit down... 😔";
    if (isHappy) return "I'm so happy! Thank you! 😊";
    return "I'm doing great! How are you? 😊";
  }
}
