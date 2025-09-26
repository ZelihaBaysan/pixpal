import 'package:flutter/material.dart';
import '../models/character.dart';

class CharacterCard extends StatelessWidget {
  final Character character;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CharacterCard({
    super.key,
    required this.character,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Character Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getPersonaColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: _getPersonaColor(),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _getPersonaEmoji(),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Character Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Personality Description
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPersonaColor().withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getPersonalitySummary(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _getPersonaColor(),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Created ${_formatDate(character.createdAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // Action Buttons
              if (onEdit != null || onDelete != null)
                Column(
                  children: [
                    if (onEdit != null)
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: onEdit,
                        tooltip: 'Edit Character',
                      ),
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: onDelete,
                        tooltip: 'Delete Character',
                        color: Colors.red,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPersonaColor() {
    // Extract persona from personality description
    final personality = character.personalityDescription.toLowerCase();
    if (personality.contains('friendly') || personality.contains('sıcakkanlı')) {
      return Colors.green;
    } else if (personality.contains('playful') || personality.contains('neşeli')) {
      return Colors.orange;
    } else if (personality.contains('caring') || personality.contains('yardımsever')) {
      return Colors.pink;
    } else if (personality.contains('energetic') || personality.contains('enerjik')) {
      return Colors.red;
    } else if (personality.contains('creative') || personality.contains('yaratıcı')) {
      return Colors.purple;
    } else if (personality.contains('calm') || personality.contains('sakin')) {
      return Colors.blue;
    }
    return Colors.grey;
  }

  String _getPersonaEmoji() {
    // Extract persona from personality description
    final personality = character.personalityDescription.toLowerCase();
    if (personality.contains('friendly') || personality.contains('sıcakkanlı')) {
      return '😊';
    } else if (personality.contains('playful') || personality.contains('neşeli')) {
      return '😄';
    } else if (personality.contains('caring') || personality.contains('yardımsever')) {
      return '🥰';
    } else if (personality.contains('energetic') || personality.contains('enerjik')) {
      return '🤩';
    } else if (personality.contains('creative') || personality.contains('yaratıcı')) {
      return '🎨';
    } else if (personality.contains('calm') || personality.contains('sakin')) {
      return '😌';
    }
    return '😊';
  }

  String _getPersonalitySummary() {
    // Get first few words of personality description
    final words = character.personalityDescription.split(' ');
    if (words.length <= 3) {
      return character.personalityDescription;
    }
    return '${words.take(3).join(' ')}...';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }
}
