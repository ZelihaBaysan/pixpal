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
  final int characterId;
  Timer? _typingTimer;

  ChatNotifier(this.api, this.characterId) : super(ChatState(characterId: characterId));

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
      // Prepare conversation history for backend
      final history = [
        for (final m in state.messages)
          {
            'role': m.role,
            'content': m.content,
          },
      ];

      // Call backend chat API
      final res = await api.postChat(
        characterId: state.characterId!,
        messages: history,
      );
      final data = Map<String, dynamic>.from(res.data as Map);
      final reply = (data['reply'] as String?)?.trim();
      final replyText = (reply == null || reply.isEmpty)
          ? "I'm here for you!"
          : reply;

      final assistantMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch + 1,
        characterId: state.characterId!,
        role: 'assistant',
        content: replyText,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        isLoading: false,
      );
    } catch (e) {
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch + 1,
        characterId: state.characterId!,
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

  String _generatePetResponse(String userMessage) {
    // Simple AI responses based on message content and pet state
    final message = userMessage.toLowerCase();
    
    // Greeting responses
    if (message.contains('hello') || message.contains('hi') || message.contains('hey')) {
      return "Hello! How are you today? 😊";
    }
    
    if (message.contains('how are you')) {
      return "I'm doing great! Thanks for asking! How about you? 😊";
    }
    
    if (message.contains('love') || message.contains('like')) {
      return "Aww, I love you too! You're the best! 😍";
    }
    
    if (message.contains('hungry') || message.contains('eat')) {
      return "I am getting a bit hungry... Could you feed me some food? 🍕";
    }
    
    if (message.contains('tired') || message.contains('sleep')) {
      return "I'm feeling sleepy... Maybe I should take a nap? 😴";
    }
    
    if (message.contains('dirty') || message.contains('shower') || message.contains('clean')) {
      return "I think I need a shower! I'm feeling a bit dirty... 🛁";
    }
    
    if (message.contains('play') || message.contains('game')) {
      return "Yes! I love playing games! Let's have some fun! 🎮";
    }
    
    if (message.contains('sad') || message.contains('bad')) {
      return "Oh no! Don't be sad! I'm here for you! *hugs* 🤗";
    }
    
    if (message.contains('happy') || message.contains('good') || message.contains('great')) {
      return "That's wonderful! I'm so happy to hear that! 😊";
    }
    
    // Default responses
    final responses = [
      "That's interesting! Tell me more! 😊",
      "Really? I'd love to hear more about that! 🤔",
      "You're so thoughtful! I appreciate you! 😊",
      "That sounds amazing! You're awesome! 🌟",
      "I'm so glad you're talking to me! 😊",
      "You always know how to make me smile! 😄",
      "I love our conversations! Keep talking! 💬",
      "You're such a great friend! 😊",
    ];
    
    return responses[DateTime.now().millisecond % responses.length];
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

final chatProvider = StateNotifierProvider.family<ChatNotifier, ChatState, int>((ref, characterId) {
  final api = ref.read(apiClientProvider);
  return ChatNotifier(api, characterId);
});
