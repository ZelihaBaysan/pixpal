import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class ShowerGame extends FlameGame with HasTapDetectors, HasCollisionDetection {
  late SpriteComponent player;
  late SpriteComponent shower;
  late SpriteComponent soap;
  late SpriteComponent towel;
  late TextComponent scoreText;
  late TextComponent timeText;
  
  int score = 0;
  double timeLeft = 60.0; // 60 seconds
  bool gameEnded = false;
  
  // Game objects positions
  Vector2 showerPos = Vector2(100, 150);
  Vector2 soapPos = Vector2(200, 300);
  Vector2 towelPos = Vector2(300, 100);
  
  // Player state
  bool hasSoap = false;
  bool hasTowel = false;
  bool isClean = false;
  
  @override
  Future<void> onLoad() async {
    super.onLoad();
    
    // Set game size
    camera.viewport = FixedResolutionViewport(Vector2(400, 400));
    
    // Create background
    final background = RectangleComponent(
      size: size,
      paint: Paint()..color = const Color(0xFF87CEEB), // Sky blue
    );
    add(background);
    
    // Create player (character sprite placeholder)
    player = SpriteComponent()
      ..size = Vector2(32, 32)
      ..position = Vector2(200, 200);
    add(player);
    
    // Create shower
    shower = RectangleComponent(
      size: Vector2(60, 80),
      position: showerPos,
      paint: Paint()..color = const Color(0xFF4169E1), // Royal blue
    );
    add(shower);
    
    // Create soap
    soap = RectangleComponent(
      size: Vector2(20, 20),
      position: soapPos,
      paint: Paint()..color = const Color(0xFFFFFFFF), // White
    );
    add(soap);
    
    // Create towel
    towel = RectangleComponent(
      size: Vector2(40, 30),
      position: towelPos,
      paint: Paint()..color = const Color(0xFFDEB887), // Burlywood
    );
    add(towel);
    
    // Create UI elements
    scoreText = TextComponent(
      text: 'Score: $score',
      position: Vector2(10, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF000000),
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
          color: Color(0xFF000000),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(timeText);
    
    // Add instructions
    final instructions = TextComponent(
      text: 'Collect soap, shower, then dry with towel!',
      position: Vector2(10, 370),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF000000),
          fontSize: 12,
        ),
      ),
    );
    add(instructions);
    
    // Start game timer
    _startTimer();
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
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Simple movement with arrow keys or touch
    // For now, we'll use a simple touch-to-move system
  }
  
  @override
  void onTapDown(TapDownInfo info) {
    if (gameEnded) return;
    
    // Move player towards tap position
    final targetPos = info.eventPosition.global;
    final direction = (targetPos - player.position).normalized();
    player.position += direction * 100; // Move 100 pixels towards target
    
    _checkCollisions();
  }
  
  void _checkCollisions() {
    // Check collision with soap
    if (_isColliding(player, soap) && !hasSoap) {
      hasSoap = true;
      soap.removeFromParent();
      score += 10;
      scoreText.text = 'Score: $score';
    }
    
    // Check collision with shower
    if (_isColliding(player, shower) && hasSoap && !isClean) {
      isClean = true;
      score += 20;
      scoreText.text = 'Score: $score';
      
      // Change player color to indicate cleanliness
      player.paint = Paint()..color = const Color(0xFF87CEEB); // Light blue
    }
    
    // Check collision with towel
    if (_isColliding(player, towel) && isClean && !hasTowel) {
      hasTowel = true;
      towel.removeFromParent();
      score += 30;
      scoreText.text = 'Score: $score';
      
      // Game completed!
      _completeGame();
    }
  }
  
  bool _isColliding(Component a, Component b) {
    final aRect = Rect.fromLTWH(a.x, a.y, a.width, a.height);
    final bRect = Rect.fromLTWH(b.x, b.y, b.width, b.height);
    return aRect.overlaps(bRect);
  }
  
  void _completeGame() {
    gameEnded = true;
    score += ((timeLeft * 10).toInt()); // Bonus points for remaining time
    
    // Show completion message
    final completionText = TextComponent(
      text: 'Shower Complete! Final Score: $score',
      position: Vector2(50, 180),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF00FF00),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(completionText);
  }
  
  void _endGame() {
    gameEnded = true;
    
    // Show game over message
    final gameOverText = TextComponent(
      text: 'Game Over! Final Score: $score',
      position: Vector2(50, 180),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFF0000),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(gameOverText);
  }
  
  // Getter for game result
  Map<String, dynamic> getGameResult() {
    return {
      'score': score,
      'completed': hasTowel,
      'timeLeft': timeLeft,
      'hpChange': hasTowel ? 15 : -5, // Gain HP if completed, lose HP if not
      'energyChange': hasTowel ? 10 : -10, // Gain energy if completed, lose if not
    };
  }
}
