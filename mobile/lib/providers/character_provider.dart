import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/character.dart';

class CharacterState {
  final List<Character> characters;
  final bool isLoading;
  final String? error;

  const CharacterState({
    this.characters = const [],
    this.isLoading = false,
    this.error,
  });

  CharacterState copyWith({
    List<Character>? characters,
    bool? isLoading,
    String? error,
  }) {
    return CharacterState(
      characters: characters ?? this.characters,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CharacterNotifier extends StateNotifier<CharacterState> {
  final ApiClient api;

  CharacterNotifier(this.api) : super(const CharacterState());

  Future<void> loadCharacters() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // In a real app, you would load characters from the backend
      // For now, we'll use empty list
      state = state.copyWith(
        isLoading: false,
        characters: [],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<Character?> createCharacter({
    required String name,
    required String persona,
    required String style,
  }) async {
    try {
      final response = await api.createCharacter(
        name: name,
        persona: persona,
        style: style,
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final character = Character.fromJson(data);

      state = state.copyWith(
        characters: [...state.characters, character],
      );

      return character;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> generateCharacterAssets(Character character) async {
    try {
      // Create avatar job
      final avatarJobRes = await api.createAiJob(type: 'avatar', payload: {
        'character_id': character.id,
        'name': character.name,
        'persona': character.persona,
        'style': character.style,
      });
      final avatarJob = Map<String, dynamic>.from(avatarJobRes.data as Map);
      final avatarJobId = (avatarJob['id'] ?? '').toString();

      // Create sprite job
      final spriteJobRes = await api.createAiJob(type: 'sprite', payload: {
        'character_id': character.id,
        'name': character.name,
        'persona': character.persona,
        'style': character.style,
      });
      final spriteJob = Map<String, dynamic>.from(spriteJobRes.data as Map);
      final spriteJobId = (spriteJob['id'] ?? '').toString();

      // Poll helper
      Future<Map<String, dynamic>?> _pollJob(String jobId) async {
        for (int i = 0; i < 30; i++) { // up to ~60s
          final res = await api.getAiJob(jobId);
          final data = Map<String, dynamic>.from(res.data as Map);
          final status = data['status'] as String?;
          if (status == 'done') return data['result'] as Map<String, dynamic>?;
          if (status == 'failed') return null;
          await Future.delayed(const Duration(seconds: 2));
        }
        return null;
      }

      final avatarResult = await _pollJob(avatarJobId);
      final spriteResult = await _pollJob(spriteJobId);

      Character updated = character;
      if (avatarResult != null) {
        final avatarUrl = avatarResult['main_image_url'] as String?;
        final expressions = (avatarResult['expressions'] as List?)?.map((e) => e as String).toList();
        updated = updated.copyWith(
          avatarUrl: avatarUrl,
          expressionUrls: expressions,
        );
      }
      if (spriteResult != null) {
        final spriteSheetUrl = spriteResult['sprite_sheet_url'] as String?;
        final spriteMeta = spriteResult['metadata'] as Map<String, dynamic>?;
        updated = updated.copyWith(
          spriteSheetUrl: spriteSheetUrl,
          spriteMeta: spriteMeta,
        );
      }

      // Update local state list
      final idx = state.characters.indexWhere((c) => c.id == updated.id);
      if (idx >= 0) {
        final updatedList = List<Character>.from(state.characters);
        updatedList[idx] = updated;
        state = state.copyWith(characters: updatedList);
      } else {
        state = state.copyWith(characters: [...state.characters, updated]);
      }
    } catch (e) {
      // Keep silent failure but record error
      state = state.copyWith(error: e.toString());
    }
  }

  Future<Character?> getCharacter(int id) async {
    try {
      final response = await api.getCharacter(id);
      final data = Map<String, dynamic>.from(response.data as Map);
      return Character.fromJson(data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> updateCharacter(int id, {
    String? name,
    String? persona,
    String? style,
  }) async {
    try {
      // This would call the update endpoint in a real app
      // For now, we'll just update the local state
      final characterIndex = state.characters.indexWhere((c) => c.id == id);
      if (characterIndex != -1) {
        final character = state.characters[characterIndex];
        final updatedCharacter = character.copyWith(
          name: name ?? character.name,
          persona: persona ?? character.persona,
          style: style ?? character.style,
        );

        final updatedCharacters = List<Character>.from(state.characters);
        updatedCharacters[characterIndex] = updatedCharacter;

        state = state.copyWith(characters: updatedCharacters);
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final characterProvider = StateNotifierProvider<CharacterNotifier, CharacterState>((ref) {
  final api = ref.read(apiClientProvider);
  return CharacterNotifier(api);
});

// AI Job Provider (moved from character_provider.dart)
class AiJobState {
  final String? jobId;
  final String status; // pending | processing | done | failed
  final Map<String, dynamic>? result;
  const AiJobState({this.jobId, required this.status, this.result});

  AiJobState copyWith({String? jobId, String? status, Map<String, dynamic>? result}) {
    return AiJobState(
      jobId: jobId ?? this.jobId,
      status: status ?? this.status,
      result: result ?? this.result,
    );
  }
}

class AiJobNotifier extends StateNotifier<AiJobState> {
  final ApiClient api;
  Timer? _timer;
  AiJobNotifier(this.api) : super(const AiJobState(status: 'idle'));

  Future<void> createAvatarJob(Map<String, dynamic> payload) async {
    final res = await api.createAiJob(type: 'avatar', payload: payload);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AiJobState(jobId: data['id'] as String?, status: data['status'] as String, result: data['result'] as Map<String, dynamic>?);
    if (state.status != 'done' && state.jobId != null) {
      _startPolling(state.jobId!);
    }
  }

  void _startPolling(String jobId) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final res = await api.getAiJob(jobId);
      final data = Map<String, dynamic>.from(res.data as Map);
      state = state.copyWith(status: data['status'] as String?, result: data['result'] as Map<String, dynamic>?);
      if (state.status == 'done' || state.status == 'failed') {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final aiJobProvider = StateNotifierProvider<AiJobNotifier, AiJobState>((ref) {
  final api = ref.read(apiClientProvider);
  return AiJobNotifier(api);
});

// apiClientProvider already defined in api_client.dart