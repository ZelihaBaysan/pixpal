import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/game_state.dart';
// Games removed for now - will add back later

// Game types enum
enum GameType { shower, hunting }

// Game result model
class GameResult {
  final int score;
  final int hpChange;
  final int energyChange;
  final bool completed;
  final Map<String, dynamic> metadata;

  GameResult({
    required this.score,
    required this.hpChange,
    required this.energyChange,
    required this.completed,
    this.metadata = const {},
  });
}

// Game state for mini games
class MiniGameState {
  final GameType? currentGame;
  final bool isPlaying;
  final GameResult? lastResult;
  final String? error;

  const MiniGameState({
    this.currentGame,
    this.isPlaying = false,
    this.lastResult,
    this.error,
  });

  MiniGameState copyWith({
    GameType? currentGame,
    bool? isPlaying,
    GameResult? lastResult,
    String? error,
  }) {
    return MiniGameState(
      currentGame: currentGame ?? this.currentGame,
      isPlaying: isPlaying ?? this.isPlaying,
      lastResult: lastResult ?? this.lastResult,
      error: error ?? this.error,
    );
  }
}

// Mini game notifier
class MiniGameNotifier extends StateNotifier<MiniGameState> {
  MiniGameNotifier() : super(const MiniGameState());

  void startGame(GameType gameType) {
    state = state.copyWith(
      currentGame: gameType,
      isPlaying: true,
      error: null,
    );
  }

  void endGame(GameResult result) {
    state = state.copyWith(
      isPlaying: false,
      lastResult: result,
      currentGame: null,
    );
  }

  void setError(String error) {
    state = state.copyWith(
      isPlaying: false,
      error: error,
      currentGame: null,
    );
  }

  void clearResult() {
    state = state.copyWith(
      lastResult: null,
      error: null,
    );
  }

      // Helper method to get game instance
      dynamic getGameInstance(GameType gameType) {
        // Games temporarily removed
        throw UnimplementedError('Games not available yet');
      }

  // Helper method to process game result
  GameResult processGameResult(dynamic gameInstance, GameType gameType) {
    final result = gameInstance.getGameResult();
    
    return GameResult(
      score: result['score'] as int,
      hpChange: result['hpChange'] as int,
      energyChange: result['energyChange'] as int,
      completed: result['completed'] as bool? ?? false,
      metadata: result,
    );
  }
}

// Character game state notifier (for HP/Energy management)
class CharacterGameNotifier extends StateNotifier<AsyncValue<GameState>> {
  final ApiClient api;
  final int? characterId;

  CharacterGameNotifier(this.api, this.characterId) : super(const AsyncValue.loading()) {
    if (characterId != null) {
      fetchGameState();
    }
  }

  Future<void> fetchGameState() async {
    if (characterId == null) {
      state = AsyncValue.error('No character selected', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      // Sync initial state
      final res = await api.syncGameState(characterId: characterId!, hp: 100, energy: 100);
      final gameState = GameState.fromJson(res.data as Map<String, dynamic>);
      state = AsyncValue.data(gameState);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateGameState({required int hp, required int energy}) async {
    if (characterId == null) return;
    try {
      final res = await api.syncGameState(characterId: characterId!, hp: hp, energy: energy);
      final updatedState = GameState.fromJson(res.data as Map<String, dynamic>);
      state = AsyncValue.data(updatedState);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> performAction(String action) async {
    if (characterId == null) return;
    state = state.when(
      data: (data) => AsyncValue.data(data.copyWith(isPerformingAction: true)),
      loading: () => const AsyncValue.loading(),
      error: (e, st) => AsyncValue.error(e, st),
    );
    try {
      final res = await api.doGameAction(characterId: characterId!, action: action);
      final updatedState = GameState.fromJson(res.data as Map<String, dynamic>);
      state = AsyncValue.data(updatedState.copyWith(isPerformingAction: false));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// Providers
final miniGameProvider = StateNotifierProvider<MiniGameNotifier, MiniGameState>((ref) {
  return MiniGameNotifier();
});

final gameProvider = StateNotifierProvider.family<CharacterGameNotifier, AsyncValue<GameState>, int?>((ref, characterId) {
  final api = ref.read(apiClientProvider);
  return CharacterGameNotifier(api, characterId);
});

// Individual game providers for easy access - temporarily disabled
// final showerGameProvider = Provider<SimpleShowerGame>((ref) {
//   return SimpleShowerGame();
// });

// final huntingGameProvider = Provider<SimpleHuntingGame>((ref) {
//   return SimpleHuntingGame();
// });