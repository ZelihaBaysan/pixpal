import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';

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
      ref.read(gameProvider.notifier).loadGameState(widget.characterId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.characterName} - Game'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: gameState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Character Display
                  Expanded(
                    flex: 2,
                    child: _CharacterDisplay(
                      characterName: widget.characterName,
                      animation: gameState.currentAnimation,
                      hp: gameState.hp,
                      energy: gameState.energy,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status Bars
                  _StatusBars(
                    hp: gameState.hp,
                    energy: gameState.energy,
                    cooldownSeconds: gameState.cooldownSecondsLeft,
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Expanded(
                    flex: 1,
                    child: _ActionButtons(
                      gameState: gameState,
                      onAction: (action) {
                        ref.read(gameProvider.notifier).performAction(action);
                      },
                    ),
                  ),

                  // Error Display
                  if (gameState.error != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        gameState.error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _CharacterDisplay extends StatelessWidget {
  final String characterName;
  final String animation;
  final int hp;
  final int energy;

  const _CharacterDisplay({
    required this.characterName,
    required this.animation,
    required this.hp,
    required this.energy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Character Sprite/Image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade300),
            ),
            child: Center(
              child: Text(
                _getAnimationEmoji(),
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            characterName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getMoodText(),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  String _getAnimationEmoji() {
    switch (animation) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'sleep':
        return '😴';
      case 'jump':
        return '🤸';
      default:
        return '😊';
    }
  }

  String _getMoodText() {
    if (hp < 20) return 'Feeling tired...';
    if (energy < 20) return 'Need some rest';
    if (hp > 80 && energy > 80) return 'Feeling great!';
    return 'Doing well';
  }
}

class _StatusBars extends StatelessWidget {
  final int hp;
  final int energy;
  final int cooldownSeconds;

  const _StatusBars({
    required this.hp,
    required this.energy,
    required this.cooldownSeconds,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // HP Bar
        Row(
          children: [
            const Icon(Icons.favorite, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: hp / 100,
                backgroundColor: Colors.red.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  hp > 50 ? Colors.red : Colors.red.shade800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('$hp/100'),
          ],
        ),
        const SizedBox(height: 8),

        // Energy Bar
        Row(
          children: [
            const Icon(Icons.flash_on, color: Colors.yellow),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: energy / 100,
                backgroundColor: Colors.yellow.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  energy > 50 ? Colors.yellow.shade700 : Colors.orange,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('$energy/100'),
          ],
        ),

        // Cooldown Display
        if (cooldownSeconds > 0)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Resting... ${cooldownSeconds}s',
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final gameState;
  final Function(String) onAction;

  const _ActionButtons({
    required this.gameState,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.5,
      children: [
        _ActionButton(
          icon: Icons.bed,
          label: 'Rest',
          color: Colors.blue,
          enabled: gameState.canRest,
          onTap: () => onAction('rest'),
        ),
        _ActionButton(
          icon: Icons.sports_esports,
          label: 'Play',
          color: Colors.green,
          enabled: gameState.canPlay,
          onTap: () => onAction('play'),
        ),
        _ActionButton(
          icon: Icons.restaurant,
          label: 'Feed',
          color: Colors.orange,
          enabled: gameState.canFeed,
          onTap: () => onAction('feed'),
        ),
        _ActionButton(
          icon: Icons.cleaning_services,
          label: 'Clean',
          color: Colors.purple,
          enabled: gameState.canClean,
          onTap: () => onAction('clean'),
        ),
        _ActionButton(
          icon: Icons.fitness_center,
          label: 'Exercise',
          color: Colors.red,
          enabled: gameState.canExercise,
          onTap: () => onAction('exercise'),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: enabled ? null : Colors.grey.shade300,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: enabled ? color : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: enabled ? color : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
