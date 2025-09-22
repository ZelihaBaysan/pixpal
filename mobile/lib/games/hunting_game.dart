import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'dart:math';

class HuntingGame extends FlameGame with HasTapDetectors, HasCollisionDetection {
  late SpriteComponent player;
  late List<SpriteComponent> animals;
  late List<SpriteComponent> obstacles;
  late TextComponent scoreText;
  late TextComponent timeText;
  late TextComponent hpText;
  
  int score = 0;
  double timeLeft = 45.0; // 45 seconds
  int playerHp = 100;
  bool gameEnded = false;
  
  // Game parameters
  int maxAnimals = 8;
  int maxObstacles = 5;
  Random random = Random();
  
  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // Set game size
    camera.viewport = FixedResolutionViewport(Vector2(400, 400));
    
    // Create background (forest)
    final background = RectangleComponent(
      size: size,
      paint: Paint()..color = const Color(0xFF228B22), // Forest green
    );
    add(background);
    
    // Create player (hunter sprite placeholder)
    player = RectangleComponent(
      size: Vector2(24, 24),
      position: Vector2(200, 200),
      paint: Paint()..color = const Color(0xFF8B4513), // Saddle brown
    );
    add(player);
    
    // Initialize lists
    animals = [];
    obstacles = [];
    
    // Create animals
    _spawnAnimals();
    
    // Create obstacles
    _spawnObstacles();
    
    // Create UI elements
    scoreText = TextComponent(
      text: 'Score: $score',
      position: Vector2(10, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(scoreText);
    
    timeText = TextComponent(
      text: 'Time: ${timeLeft.toInt()}',
      position: Vector2(10, 30),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(timeText);
    
    hpText = TextComponent(
      text: 'HP: $playerHp',
      position: Vector2(10, 50),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(hpText);
    
    // Add instructions
    final instructions = TextComponent(
      text: 'Tap to hunt animals! Avoid obstacles!',
      position: Vector2(10, 370),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 12,
        ),
      ),
    );
    add(instructions);
    
    // Start game timer
    _startTimer();
    
    // Start animal movement
    _startAnimalMovement();
  }
  
  void _spawnAnimals() {
    for (int i = 0; i < maxAnimals; i++) {
      final animal = RectangleComponent(
        size: Vector2(20, 20),
        position: Vector2(
          random.nextDouble() * (size.x - 20),
          random.nextDouble() * (size.y - 20),
        ),
        paint: Paint()..color = _getAnimalColor(i % 3),
      );
      animals.add(animal);
      add(animal);
    }
  }
  
  void _spawnObstacles() {
    for (int i = 0; i < maxObstacles; i++) {
      final obstacle = RectangleComponent(
        size: Vector2(30, 30),
        position: Vector2(
          random.nextDouble() * (size.x - 30),
          random.nextDouble() * (size.y - 30),
        ),
        paint: Paint()..color = const Color(0xFF654321), // Dark brown
      );
      obstacles.add(obstacle);
      add(obstacle);
    }
  }
  
  Color _getAnimalColor(int type) {
    switch (type) {
      case 0: return const Color(0xFFFF6347); // Tomato (rabbit)
      case 1: return const Color(0xFFD2691E); // Chocolate (deer)
      case 2: return const Color(0xFF8B4513); // Saddle brown (bear)
      default: return const Color(0xFFFF6347);
    }
  }
  
  void _startTimer() {
    add(TimerComponent(
      period: 0.1,
      repeat: true,
      onTick: () {
        if (!gameEnded) {
          timeLeft -= 0.1;
          timeText.text = 'Time: ${timeLeft.toInt()}';
          
          if (timeLeft <= 0) {
            _endGame();
          }
        }
      },
    ));
  }
  
  void _startAnimalMovement() {
    add(TimerComponent(
      period: 2.0,
      repeat: true,
      onTick: () {
        if (!gameEnded) {
          _moveAnimals();
        }
      },
    ));
  }
  
  void _moveAnimals() {
    for (final animal in animals) {
      if (animal.parent != null) {
        // Random movement
        final dx = (random.nextDouble() - 0.5) * 100;
        final dy = (random.nextDouble() - 0.5) * 100;
        
        animal.position += Vector2(dx, dy);
        
        // Keep within bounds
        animal.position.x = animal.position.x.clamp(0, size.x - animal.width);
        animal.position.y = animal.position.y.clamp(0, size.y - animal.height);
      }
    }
  }
  
  @override
  void onTapDown(TapDownInfo info) {
    if (gameEnded) return;
    
    // Move player towards tap position
    final targetPos = info.eventPosition.global;
    final direction = (targetPos - player.position).normalized();
    player.position += direction * 80; // Move towards target
    
    // Keep player within bounds
    player.position.x = player.position.x.clamp(0, size.x - player.width);
    player.position.y = player.position.y.clamp(0, size.y - player.height);
    
    _checkCollisions();
  }
  
  void _checkCollisions() {
    // Check collision with animals
    for (int i = animals.length - 1; i >= 0; i--) {
      final animal = animals[i];
      if (animal.parent != null && _isColliding(player, animal)) {
        // Hunt the animal
        final animalType = i % 3;
        int points = 0;
        int hpChange = 0;
        
        switch (animalType) {
          case 0: // Rabbit
            points = 10;
            hpChange = 5;
            break;
          case 1: // Deer
            points = 20;
            hpChange = 10;
            break;
          case 2: // Bear
            points = 30;
            hpChange = 15;
            break;
        }
        
        score += points;
        playerHp += hpChange;
        
        // Remove animal and spawn new one
        animal.removeFromParent();
        _spawnNewAnimal();
        
        _updateUI();
      }
    }
    
    // Check collision with obstacles
    for (final obstacle in obstacles) {
      if (_isColliding(player, obstacle)) {
        playerHp -= 10;
        _updateUI();
        
        // Push player away from obstacle
        final direction = (player.position - obstacle.position).normalized();
        player.position += direction * 30;
        
        if (playerHp <= 0) {
          _endGame();
          return;
        }
      }
    }
  }
  
  void _spawnNewAnimal() {
    final animal = RectangleComponent(
      size: Vector2(20, 20),
      position: Vector2(
        random.nextDouble() * (size.x - 20),
        random.nextDouble() * (size.y - 20),
      ),
      paint: Paint()..color = _getAnimalColor(random.nextInt(3)),
    );
    animals.add(animal);
    add(animal);
  }
  
  void _updateUI() {
    scoreText.text = 'Score: $score';
    hpText.text = 'HP: $playerHp';
  }
  
  bool _isColliding(Component a, Component b) {
    final aRect = Rect.fromLTWH(a.x, a.y, a.width, a.height);
    final bRect = Rect.fromLTWH(b.x, b.y, b.width, b.height);
    return aRect.overlaps(bRect);
  }
  
  void _endGame() {
    gameEnded = true;
    
    // Calculate final score with HP bonus
    final finalScore = score + (playerHp * 2);
    
    // Show game over message
    final gameOverText = TextComponent(
      text: 'Hunt Complete! Final Score: $finalScore',
      position: Vector2(50, 180),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFD700),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(gameOverText);
  }
  
  // Getter for game result
  Map<String, dynamic> getGameResult() {
    final finalScore = score + (playerHp * 2);
    return {
      'score': finalScore,
      'animalsHunted': maxAnimals - animals.where((a) => a.parent != null).length,
      'hpChange': (playerHp - 100), // HP change from hunting
      'energyChange': -20, // Hunting is tiring
      'timeLeft': timeLeft,
    };
  }
}
