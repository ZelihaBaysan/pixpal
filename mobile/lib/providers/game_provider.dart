import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/game_state.dart';

class GameState {
  final int? characterId;
  final int hp;
  final int energy;
  final DateTime? cooldownUntil;
  final bool isLoading;
  final String? error;
  final String currentAnimation;

  const GameState({
    this.characterId,
    this.hp = 100,
    this.energy = 100,
    this.cooldownUntil,
    this.isLoading = false,
    this.error,
    this.currentAnimation = 'idle',
  });

  GameState copyWith({
    int? characterId,
    int? hp,
    int? energy,
    DateTime? cooldownUntil,
    bool? isLoading,
    String? error,
    String? currentAnimation,
  }) {
    return GameState(
      characterId: characterId ?? this.characterId,
      hp: hp ?? this.hp,
      energy: energy ?? this.energy,
      cooldownUntil: cooldownUntil ?? this.cooldownUntil,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentAnimation: currentAnimation ?? this.currentAnimation,
    );
  }

  bool get canRest => !isOnCooldown && energy < 100;
  bool get canPlay => !isOnCooldown && hp > 10;
  bool get canFeed => !isOnCooldown;
  bool get canClean => !isOnCooldown;
  bool get canExercise => !isOnCooldown && hp > 20;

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
}

class GameNotifier extends StateNotifier<GameState> {
  final ApiClient api;
  Timer? _updateTimer;

  GameNotifier(this.api) : super(const GameState());

  Future<void> loadGameState(int characterId) async {
    state = state.copyWith(
      characterId: characterId,
      isLoading: true,
      error: null,
    );

    try {
      // For now, we'll start with default values
      // In a real app, you would load the game state from the backend
      state = state.copyWith(
        isLoading: false,
        hp: 100,
        energy: 100,
        cooldownUntil: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> performAction(String action) async {
    if (state.characterId == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await api.doGameAction(
        characterId: state.characterId!,
        action: action,
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      
      DateTime? cooldownUntil;
      if (data['cooldown_until'] != null) {
        cooldownUntil = DateTime.fromMillisecondsSinceEpoch(
          (data['cooldown_until'] as int) * 1000
        );
      }

      state = state.copyWith(
        hp: data['hp'] as int,
        energy: data['energy'] as int,
        cooldownUntil: cooldownUntil,
        isLoading: false,
      );

      // Update animation based on action
      _updateAnimationForAction(action);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> syncGameState() async {
    if (state.characterId == null) return;

    try {
      final response = await api.syncGameState(
        characterId: state.characterId!,
        hp: state.hp,
        energy: state.energy,
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      
      DateTime? cooldownUntil;
      if (data['cooldown_until'] != null) {
        cooldownUntil = DateTime.fromMillisecondsSinceEpoch(
          (data['cooldown_until'] as int) * 1000
        );
      }

      state = state.copyWith(
        hp: data['hp'] as int,
        energy: data['energy'] as int,
        cooldownUntil: cooldownUntil,
      );
    } catch (e) {
      // Silently fail for sync operations
      print('Failed to sync game state: $e');
    }
  }

  void _updateAnimationForAction(String action) {
    String animation;
    switch (action) {
      case 'rest':
        animation = 'sleep';
        break;
      case 'play':
        animation = 'happy';
        break;
      case 'feed':
        animation = 'happy';
        break;
      case 'clean':
        animation = 'idle';
        break;
      case 'exercise':
        animation = 'jump';
        break;
      default:
        animation = 'idle';
    }

    state = state.copyWith(currentAnimation: animation);

    // Reset to idle after 2 seconds
    Timer(const Duration(seconds: 2), () {
      state = state.copyWith(currentAnimation: 'idle');
    });
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  final api = ref.read(apiClientProvider);
  return GameNotifier(api);
});
