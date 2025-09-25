import 'package:flutter/material.dart';
import '../models/pet_state.dart';
import '../models/mood.dart';
import '../theme/pixpal_theme.dart';

class PetStatusBar extends StatelessWidget {
  final PetState petState;

  const PetStatusBar({
    super.key,
    required this.petState,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PixPalTheme.warningColor.withOpacity(0.15),
            PixPalTheme.accentColor.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(
            color: PixPalTheme.textLight,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Status message
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  petState.moodEmoji,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    petState.statusMessage,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Status bars
          Row(
            children: [
              Expanded(
                child: _StatusBar(
                  icon: Icons.restaurant,
                  label: "Hunger",
                  value: petState.bars.hunger,
                  color: petState.isHungry ? PixPalTheme.errorColor : PixPalTheme.secondaryColor,
                  isLow: petState.isHungry,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusBar(
                  icon: Icons.bedtime,
                  label: "Sleep",
                  value: petState.bars.sleep,
                  color: petState.isTired ? PixPalTheme.errorColor : PixPalTheme.warningColor,
                  isLow: petState.isTired,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusBar(
                  icon: Icons.shower,
                  label: "Hygiene",
                  value: petState.bars.cleanliness,
                  color: petState.isDirty ? PixPalTheme.errorColor : PixPalTheme.accentColor,
                  isLow: petState.isDirty,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MoodBar(
                  value: (petState.mood.valence * 50).toInt(),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Money
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: PixPalTheme.secondaryColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.monetization_on, size: 16, color: PixPalTheme.accentColor),
                const SizedBox(width: 4),
                Text(
                  "${petState.bars.money} coins",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: PixPalTheme.accentColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final bool isLow;

  const _StatusBar({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isLow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isLow ? PixPalTheme.errorColor : PixPalTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        LinearProgressIndicator(
          value: value / 100,
          backgroundColor: PixPalTheme.textLight,
          valueColor: AlwaysStoppedAnimation<Color>(
            isLow ? PixPalTheme.errorColor : color,
          ),
          minHeight: 4,
        ),
        Text(
          "$value%",
          style: TextStyle(
            fontSize: 8,
            color: isLow ? PixPalTheme.errorColor : PixPalTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MoodBar extends StatelessWidget {
  final int value; // -50 to +50

  const _MoodBar({required this.value});

  @override
  Widget build(BuildContext context) {
    final normalizedValue = (value + 50) / 100; // Convert to 0-1
    final isPositive = value >= 0;
    
    return Column(
      children: [
        Row(
          children: [
            Icon(
              isPositive ? Icons.sentiment_very_satisfied : Icons.sentiment_very_dissatisfied,
              size: 12,
              color: isPositive ? PixPalTheme.accentColor : PixPalTheme.errorColor,
            ),
            const SizedBox(width: 4),
            const Text(
              "Mood",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: PixPalTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        LinearProgressIndicator(
          value: normalizedValue,
          backgroundColor: PixPalTheme.textLight,
          valueColor: AlwaysStoppedAnimation<Color>(
            isPositive ? PixPalTheme.accentColor : PixPalTheme.errorColor,
          ),
          minHeight: 4,
        ),
        Text(
          isPositive ? "+$value" : "$value",
          style: TextStyle(
            fontSize: 8,
            color: isPositive ? PixPalTheme.accentColor : PixPalTheme.errorColor,
          ),
        ),
      ],
    );
  }
}
