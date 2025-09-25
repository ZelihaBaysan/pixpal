import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/character.dart';
import '../providers/chat_provider.dart';
import '../providers/pet_provider.dart';
import '../theme/pixpal_theme.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/pet_status_bar.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final Character character;

  const ChatRoomScreen({
    super.key,
    required this.character,
  });

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Auto-decrease pet stats every 30 seconds
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        ref.read(petProvider(widget.character.id).notifier).decreaseStatsOverTime();
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _messageController.clear();

    // Send message to chat provider
    await ref.read(chatProvider(widget.character.id).notifier).sendMessage(message);

    // Update pet mood based on message content
    int moodChange = 0;
    if (message.toLowerCase().contains('love') || 
        message.toLowerCase().contains('happy') ||
        message.toLowerCase().contains('good')) {
      moodChange = 5;
    } else if (message.toLowerCase().contains('bad') ||
               message.toLowerCase().contains('sad') ||
               message.toLowerCase().contains('angry')) {
      moodChange = -3;
    } else {
      moodChange = 1; // Any conversation is good
    }

    await ref.read(petProvider(widget.character.id).notifier).chatWithPet(moodChange);

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final petAsync = ref.watch(petProvider(widget.character.id));
    final chatAsync = ref.watch(chatProvider(widget.character.id));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Pet avatar with mood indicator
            petAsync.when(
              data: (petState) {
                // Choose expression image by mood if available on character
                String? exprUrl = widget.character.avatarUrl;
                final expressionList = widget.character.expressionUrls ?? const <String>[];
                final key = chatAsync.messages.isNotEmpty
                    ? chatAsync.messages.last.expressionKey
                    : null;
                if (key != null && expressionList.isNotEmpty) {
                  // If we had keyed expressions we would map here; fallback to first
                  exprUrl = expressionList.first;
                } else if (exprUrl == null && expressionList.isNotEmpty) {
                  exprUrl = expressionList.first;
                }

                ImageProvider? imgProvider;
                if (exprUrl != null) {
                  if (exprUrl.startsWith('data:image')) {
                    try {
                      final base64Data = exprUrl.split(',').last;
                      final bytes = base64Decode(base64Data);
                      imgProvider = MemoryImage(bytes);
                    } catch (_) {}
                  } else {
                    imgProvider = NetworkImage(exprUrl);
                  }
                }

                return Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PixPalTheme.warningColor.withOpacity(0.2),
                    border: Border.all(
                      color: petState.isHappy
                          ? PixPalTheme.accentColor
                          : petState.isSad
                              ? PixPalTheme.errorColor
                              : PixPalTheme.textSecondary,
                      width: 2,
                    ),
                    image: imgProvider != null
                        ? DecorationImage(
                            image: imgProvider,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: imgProvider == null
                      ? Center(
                          child: Text(
                            petState.moodEmoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        )
                      : null,
                );
              },
              loading: () => const CircleAvatar(
                radius: 20,
                child: Icon(Icons.pets),
              ),
              error: (_, __) => const CircleAvatar(
                radius: 20,
                child: Icon(Icons.error),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.character.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  petAsync.when(
                    data: (petState) => Text(
                      petState.moodDescription,
                      style: TextStyle(
                        fontSize: 12,
                        color: petState.isHappy ? PixPalTheme.accentColor :
                               petState.isSad ? PixPalTheme.errorColor : PixPalTheme.textSecondary,
                      ),
                    ),
                    loading: () => const Text(
                      "Loading...",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    error: (_, __) => const Text(
                      "Error",
                      style: TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              // Navigate to rooms
              _showRoomSelector(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Pet status bar
          petAsync.when(
            data: (petState) => PetStatusBar(petState: petState),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => Container(
              padding: const EdgeInsets.all(8),
              color: PixPalTheme.errorColor.withOpacity(0.1),
              child: const Text(
                "Error loading pet status",
                style: TextStyle(color: PixPalTheme.errorColor),
              ),
            ),
          ),

          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: chatAsync.messages.length,
              itemBuilder: (context, index) {
                final message = chatAsync.messages[index];
                return ChatBubble(
                  message: message,
                  isUser: message.role == 'user',
                  petState: petAsync.value,
                );
              },
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: PixPalTheme.softShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    maxLines: null,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRoomSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Choose a Room",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _RoomOption(
              icon: Icons.bed,
              title: "Bedroom",
              subtitle: "Sleep and rest",
              onTap: () {
                Navigator.pop(context);
                // Navigate to bedroom
              },
            ),
            _RoomOption(
              icon: Icons.kitchen,
              title: "Kitchen",
              subtitle: "Cook and eat",
              onTap: () {
                Navigator.pop(context);
                // Navigate to kitchen
              },
            ),
            _RoomOption(
              icon: Icons.bathroom,
              title: "Bathroom",
              subtitle: "Shower and clean",
              onTap: () {
                Navigator.pop(context);
                // Navigate to bathroom
              },
            ),
            _RoomOption(
              icon: Icons.games,
              title: "Games",
              subtitle: "Play and earn money",
              onTap: () {
                Navigator.pop(context);
                // Navigate to games
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoomOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 32),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
