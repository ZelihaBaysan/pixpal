import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../widgets/game_hud.dart';

class SimpleGameScreen extends ConsumerStatefulWidget {
  final int characterId;
  final String characterName;

  const SimpleGameScreen({
    super.key,
    required this.characterId,
    required this.characterName,
  });

  @override
  ConsumerState<SimpleGameScreen> createState() => _SimpleGameScreenState();
}

class _SimpleGameScreenState extends ConsumerState<SimpleGameScreen> {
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
                      Icon(
                        Icons.pets,
                        size: 128,
                        color: Colors.blue.shade300,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Welcome ${widget.characterName}!',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 20),
                      const Text('Your character is ready for adventures!'),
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
                    const SizedBox(height: 20),
                    Text(
                      'Mini Games (Coming Soon!)',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Mini games coming soon!')),
                        );
                      },
                      child: const Text('Play Shower Game'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Mini games coming soon!')),
                        );
                      },
                      child: const Text('Play Hunting Game'),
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
