import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/chat_message.dart';
import '../models/mood.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final int? characterId;
  final int? sessionId;
  final Mood mood;
  final Bars bars;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.characterId,
    this.sessionId,
    this.mood = const Mood(valence: 0, arousal: 0.4),
    this.bars = const Bars(hunger: 50, sleep: 50, cleanliness: 50, mood: 50, money: 0),
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    int? characterId,
    int? sessionId,
    Mood? mood,
    Bars? bars,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      characterId: characterId ?? this.characterId,
      sessionId: sessionId ?? this.sessionId,
      mood: mood ?? this.mood,
      bars: bars ?? this.bars,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ApiClient api;
  final int characterId;
  ChatNotifier(this.api, this.characterId)
      : super(ChatState(characterId: characterId));

  Future<void> loadChat(int characterId) async {
    state = state.copyWith(
      characterId: characterId,
      messages: [],
      isLoading: true,
      error: null,
    );

    // TODO: sohbet geçmişi için backend entegrasyonu eklenecek.
    state = state.copyWith(isLoading: false, messages: []);
  }

  Future<void> sendMessage(String content) async {
    if (state.characterId == null) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch,
      characterId: state.characterId!,
      role: 'user',
      content: content,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );

    try {
      final payload = {
        'character_id': state.characterId,
        'session_id': state.sessionId,
        'text': content,
      };
      final res = await api.sendChat(payload: payload);
      final data = Map<String, dynamic>.from(res.data as Map);

      final reply = data['reply'] as Map<String, dynamic>;
      final moodJson = data['mood'] as Map<String, dynamic>;
      final barsJson = data['bars'] as Map<String, dynamic>;

      final assistantMessage = ChatMessage(
        id: reply['id'] as int,
        characterId: state.characterId!,
        role: reply['sender'] as String,
        content: reply['text'] as String,
        timestamp: DateTime.parse(reply['created_at'] as String),
        valenceDelta: (reply['mood_delta']?['valence_delta'] as num?)?.toDouble(),
        arousalDelta: (reply['mood_delta']?['arousal_delta'] as num?)?.toDouble(),
        expressionKey: reply['expression_key'] as String?,
      );

      state = state.copyWith(
        sessionId: data['session_id'] as int?,
        messages: [...state.messages, assistantMessage],
        mood: Mood.fromJson(moodJson),
        bars: Bars.fromJson(barsJson),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearChat() {
    state = state.copyWith(
      messages: [],
      error: null,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

}

final chatProvider = StateNotifierProvider.family<ChatNotifier, ChatState, int>((ref, characterId) {
  final api = ref.read(apiClientProvider);
  return ChatNotifier(api, characterId);
});
