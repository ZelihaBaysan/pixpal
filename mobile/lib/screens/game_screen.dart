import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../providers/character_provider.dart';
import '../widgets/game_hud.dart';
import '../games/shower_game.dart';
import '../games/hunting_game.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flame/game.dart';

class GameScreen extends ConsumerStatefulWidget {
  final int characterId;
  final String characterName;

  const GameScreen({super.key, required this.characterId, required this.characterName});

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
    final gameStateAsync = ref.watch(gameProvider(widget.characterId));
    final characterAsync = ref.watch(characterProvider.notifier).getCharacter(widget.characterId);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.characterName}\'s Adventure'),
        actions: [
          IconButton(
            icon: const Icon(Icons.games),
            onPressed: () => _showGameSelection(context),
          ),
        ],
      ),
      body: gameStateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (gameState) {
          return FutureBuilder<Character?>(
            future: characterAsync,
            builder: (context, snapshot) {
              final character = snapshot.data;
              return Column(
                children: [
                  GameHud(
                    hp: gameState.hp,
                    energy: gameState.energy,
                    cooldownUntil: gameState.cooldownUntil,
                  ),
                  Expanded(
                    child: Center(
                      child: character?.spriteSheetUrl != null
                          ? CachedNetworkImage(
                              imageUrl: character!.spriteSheetUrl!,
                              placeholder: (context, url) => const CircularProgressIndicator(),
                              errorWidget: (context, url, error) => const Icon(Icons.error),
                              height: 128,
                              width: 128,
                            )
                          : const Text('No sprite yet. Create one!'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        ElevatedButton(
                          onPressed: gameState.isPerformingAction || (gameState.cooldownUntil != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 < gameState.cooldownUntil!)
                              ? null
                              : () => ref.read(gameProvider(widget.characterId).notifier).performAction('rest'),
                          child: const Text('Rest (Restore Energy)'),
                        ),
                        ElevatedButton(
                          onPressed: gameState.isPerformingAction || (gameState.cooldownUntil != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 < gameState.cooldownUntil!)
                              ? null
                              : () => ref.read(gameProvider(widget.characterId).notifier).performAction('play'),
                          child: const Text('Play (Decrease HP, Energy)'),
                        ),
                        ElevatedButton(
                          onPressed: gameState.isPerformingAction || (gameState.cooldownUntil != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 < gameState.cooldownUntil!)
                              ? null
                              : () => ref.read(gameProvider(widget.characterId).notifier).performAction('feed'),
                          child: const Text('Feed (Restore HP)'),
                        ),
                        ElevatedButton(
                          onPressed: gameState.isPerformingAction || (gameState.cooldownUntil != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 < gameState.cooldownUntil!)
                              ? null
                              : () => ref.read(gameProvider(widget.characterId).notifier).performAction('clean'),
                          child: const Text('Clean (Restore Energy)'),
                        ),
                        ElevatedButton(
                          onPressed: gameState.isPerformingAction || (gameState.cooldownUntil != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 < gameState.cooldownUntil!)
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
          );
        },
      ),
    );
  }

  void _showGameSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose a Mini Game',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.shower),
              title: const Text('Shower Game'),
              subtitle: const Text('Clean up and restore HP!'),
              onTap: () {
                Navigator.pop(context);
                _startShowerGame(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.hunting),
              title: const Text('Hunting Game'),
              subtitle: const Text('Hunt for food and restore energy!'),
              onTap: () {
                Navigator.pop(context);
                _startHuntingGame(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _startShowerGame(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _GameWrapper(
          game: ShowerGame(),
          gameType: GameType.shower,
          characterId: widget.characterId,
          characterName: widget.characterName,
        ),
      ),
    );
  }

  void _startHuntingGame(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _GameWrapper(
          game: HuntingGame(),
          gameType: GameType.hunting,
          characterId: widget.characterId,
          characterName: widget.characterName,
        ),
      ),
    );
  }
}

class _GameWrapper extends ConsumerStatefulWidget {
  final dynamic game;
  final GameType gameType;
  final int characterId;
  final String characterName;

  const _GameWrapper({
    required this.game,
    required this.gameType,
    required this.characterId,
    required this.characterName,
  });

  @override
  ConsumerState<_GameWrapper> createState() => _GameWrapperState();
}

class _GameWrapperState extends ConsumerState<_GameWrapper> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.characterName} - ${widget.gameType.name.toUpperCase()}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: GameWidget(game: widget.game).addGameResultListener(
        onGameEnd: (result) {
          _processGameResult(result);
        },
      ),
    );
  }

  void _processGameResult(Map<String, dynamic> result) {
    final hpChange = result['hpChange'] as int? ?? 0;
    final energyChange = result['energyChange'] as int? ?? 0;
    
    // Update game state through the provider
    ref.read(gameProvider(widget.characterId).notifier).updateGameState(
      hp: (100 + hpChange).clamp(0, 100),
      energy: (100 + energyChange).clamp(0, 100),
    );
    
    // Show result dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Game Complete!'),
        content: Text(
          'Score: ${result['score']}\n'
          'HP Change: ${hpChange >= 0 ? '+' : ''}$hpChange\n'
          'Energy Change: ${energyChange >= 0 ? '+' : ''}$energyChange',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

extension GameWidgetExtension on GameWidget {
  Widget addGameResultListener({required Function(Map<String, dynamic>) onGameEnd}) {
    return this;
  }
}