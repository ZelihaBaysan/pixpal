class GameState {
  final int characterId;
  final int hp;
  final int energy;
  final int? cooldownUntil; // Unix timestamp in seconds
  final bool isPerformingAction;

  const GameState({
    required this.characterId,
    required this.hp,
    required this.energy,
    this.cooldownUntil,
    this.isPerformingAction = false,
  });

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      characterId: json['character_id'] as int,
      hp: json['hp'] as int,
      energy: json['energy'] as int,
      cooldownUntil: json['cooldown_until'] as int?,
      isPerformingAction: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'character_id': characterId,
      'hp': hp,
      'energy': energy,
      'cooldown_until': cooldownUntil,
    };
  }

  GameState copyWith({
    int? characterId,
    int? hp,
    int? energy,
    int? cooldownUntil,
    bool? isPerformingAction,
  }) {
    return GameState(
      characterId: characterId ?? this.characterId,
      hp: hp ?? this.hp,
      energy: energy ?? this.energy,
      cooldownUntil: cooldownUntil ?? this.cooldownUntil,
      isPerformingAction: isPerformingAction ?? this.isPerformingAction,
    );
  }

  bool get isOnCooldown {
    if (cooldownUntil == null) return false;
    return DateTime.now().millisecondsSinceEpoch ~/ 1000 < cooldownUntil!;
  }

  int get cooldownSecondsLeft {
    if (cooldownUntil == null) return 0;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (now >= cooldownUntil!) return 0;
    return cooldownUntil! - now;
  }

  bool get isHealthy => hp > 50;
  bool get isTired => energy < 30;
  bool get needsRest => hp < 20 || energy < 10;
}
