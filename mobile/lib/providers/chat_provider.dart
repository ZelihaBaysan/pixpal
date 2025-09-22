import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/chat_message.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final int? characterId;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.characterId,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    int? characterId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      characterId: characterId ?? this.characterId,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ApiClient api;
  Timer? _typingTimer;

  ChatNotifier(this.api) : super(const ChatState());

  Future<void> loadChat(int characterId) async {
    state = state.copyWith(
      characterId: characterId,
      messages: [],
      isLoading: true,
      error: null,
    );

    try {
      // In a real app, you would load chat history from the backend
      // For now, we'll start with an empty chat
      state = state.copyWith(
        isLoading: false,
        messages: [],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> sendMessage(String content) async {
    if (state.characterId == null) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch,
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
      final response = await api.postChat(
        characterId: state.characterId!,
        messages: [
          {"role": "user", "content": content}
        ],
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final reply = data['reply'] as String;

      final assistantMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch + 1,
        role: 'assistant',
        content: reply,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        isLoading: false,
      );
    } catch (e) {
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch + 1,
        role: 'assistant',
        content: "Sorry, I'm having trouble responding right now. Please try again later.",
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isLoading: false,
        error: e.toString(),
      );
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

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final api = ref.read(apiClientProvider);
  return ChatNotifier(api);
});
