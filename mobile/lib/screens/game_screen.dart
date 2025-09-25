import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../widgets/game_hud.dart';
import '../models/character.dart';
import '../theme/pixpal_theme.dart';

class GameScreen extends ConsumerStatefulWidget {
  final int characterId;
  final String characterName;

  const GameScreen({
    super.key,
    required this.characterId,
    required this.characterName,
  });

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameProvider(widget.characterId).notifier).fetchGameState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final characterGameAsync = ref.watch(gameProvider(widget.characterId));

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.characterName}\'s Adventure'),
      ),
      body: characterGameAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (gameState) {
          return Column(
            children: [
              GameHud(
                hp: gameState.hp,
                energy: gameState.energy,
                cooldownUntil: gameState.cooldownUntil,
                characterName: widget.characterName,
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: PixPalTheme.warningColor.withOpacity(0.2),
                          border: Border.all(color: PixPalTheme.warningColor, width: 2),
                        ),
                        child: const Icon(
                          Icons.pets,
                          size: 64,
                          color: PixPalTheme.warningColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Mini-games are temporarily disabled.',
                        style: TextStyle(
                          fontSize: 16,
                          color: PixPalTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: gameState.isPerformingAction || gameState.isOnCooldown
                          ? null
                          : () => ref.read(gameProvider(widget.characterId).notifier).performAction('rest'),
                      child: const Text('Rest (Restore Energy)'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: gameState.isPerformingAction || gameState.isOnCooldown
                          ? null
                          : () => ref.read(gameProvider(widget.characterId).notifier).performAction('play'),
                      child: const Text('Play (Decrease HP, Energy)'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: gameState.isPerformingAction || gameState.isOnCooldown
                          ? null
                          : () => ref.read(gameProvider(widget.characterId).notifier).performAction('feed'),
                      child: const Text('Feed (Restore HP)'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: gameState.isPerformingAction || gameState.isOnCooldown
                          ? null
                          : () => ref.read(gameProvider(widget.characterId).notifier).performAction('clean'),
                      child: const Text('Clean (Restore Energy)'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: gameState.isPerformingAction || gameState.isOnCooldown
                          ? null
                          : () => ref.read(gameProvider(widget.characterId).notifier).performAction('exercise'),
                      child: const Text('Exercise (Decrease HP, Energy)'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}