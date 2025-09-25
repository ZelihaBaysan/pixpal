import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/pet_state.dart';
import 'package:pix_pal/theme/pix_pal_theme.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isUser;
  final PetState? petState;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.petState,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _buildPetAvatar(),
          if (!isUser) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser 
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyle(
                      color: isUser ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: isUser 
                          ? Colors.white.withOpacity(0.7)
                          : Theme.of(context).textTheme.bodySmall?.color ?? Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
          if (isUser) _buildUserAvatar(),
        ],
      ),
    );
  }

  Widget _buildPetAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: petState?.isHappy == true
            ? PixPalTheme.accentColor.withOpacity(0.2)
            : (message.expressionKey == 'sad')
                ? PixPalTheme.errorColor.withOpacity(0.15)
                : PixPalTheme.warningColor.withOpacity(0.2),
        border: Border.all(
          color: petState?.isHappy == true
              ? PixPalTheme.accentColor
              : (message.expressionKey == 'sad')
                  ? PixPalTheme.errorColor
                  : PixPalTheme.textSecondary,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          petState?.moodEmoji ?? message.expressionKey ?? "😊",
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: PixPalTheme.warningColor.withOpacity(0.15),
        border: Border.all(
          color: PixPalTheme.warningColor,
          width: 2,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          color: PixPalTheme.warningColor,
          size: 20,
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return "now";
    } else if (difference.inHours < 1) {
      return "${difference.inMinutes}m";
    } else if (difference.inDays < 1) {
      return "${difference.inHours}h";
    } else {
      return "${difference.inDays}d";
    }
  }
}