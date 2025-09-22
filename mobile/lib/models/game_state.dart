class GameState {
  final int characterId;
  final int hp;
  final int energy;
  final DateTime? cooldownUntil;

  const GameState({
    required this.characterId,
    required this.hp,
    required this.energy,
    this.cooldownUntil,
  });

  factory GameState.fromJson(Map<String, dynamic> json) {
    DateTime? cooldownUntil;
    if (json['cooldown_until'] != null) {
      cooldownUntil = DateTime.fromMillisecondsSinceEpoch(
        (json['cooldown_until'] as int) * 1000
      );
    }

    return GameState(
      characterId: json['character_id'] as int,
      hp: json['hp'] as int,
      energy: json['energy'] as int,
      cooldownUntil: cooldownUntil,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'character_id': characterId,
      'hp': hp,
      'energy': energy,
      'cooldown_until': cooldownUntil?.millisecondsSinceEpoch,
    };
  }

  bool get isOnCooldown {
    if (cooldownUntil == null) return false;
    return DateTime.now().isBefore(cooldownUntil!);
  }

  int get cooldownSecondsLeft {
    if (cooldownUntil == null) return 0;
    final now = DateTime.now();
    if (now.isAfter(cooldownUntil!)) return 0;
    return cooldownUntil!.difference(now).inSeconds;
  }

  bool get isHealthy => hp > 50;
  bool get isTired => energy < 30;
  bool get needsRest => hp < 20 || energy < 10;
}
