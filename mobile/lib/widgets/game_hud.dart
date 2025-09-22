import 'package:flutter/material.dart';

class GameHUD extends StatelessWidget {
  final int hp;
  final int energy;
  final int? cooldownSeconds;
  final String characterName;
  final VoidCallback? onMenuTap;

  const GameHUD({
    super.key,
    required this.hp,
    required this.energy,
    this.cooldownSeconds,
    required this.characterName,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                characterName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (onMenuTap != null)
                IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: onMenuTap,
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Status Bars
          Row(
            children: [
              // HP Bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.favorite, color: Colors.red, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'HP',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$hp/100',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: hp / 100,
                      backgroundColor: Colors.red.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        hp > 50 ? Colors.red : Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Energy Bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flash_on, color: Colors.yellow, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Energy',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$energy/100',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: energy / 100,
                      backgroundColor: Colors.yellow.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        energy > 50 ? Colors.yellow.shade700 : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Cooldown Display
          if (cooldownSeconds != null && cooldownSeconds! > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: Colors.orange.shade800,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Resting... ${cooldownSeconds}s',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Status Indicators
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hp < 20)
                _StatusIndicator(
                  icon: Icons.warning,
                  text: 'Low HP',
                  color: Colors.red,
                ),
              if (energy < 20)
                _StatusIndicator(
                  icon: Icons.battery_alert,
                  text: 'Low Energy',
                  color: Colors.orange,
                ),
              if (hp > 80 && energy > 80)
                _StatusIndicator(
                  icon: Icons.star,
                  text: 'Great!',
                  color: Colors.green,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatusIndicator({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
