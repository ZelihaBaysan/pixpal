import 'package:flutter/material.dart';
import '../theme/pixpal_theme.dart';

class PixPalLogo extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;
  final bool showText;

  const PixPalLogo({
    super.key,
    this.size = 80.0,
    this.onTap,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: PixPalTheme.warmGradient,
          boxShadow: PixPalTheme.softShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo Icon
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size / 2),
                boxShadow: PixPalTheme.softShadow,
              ),
              child: Icon(
                Icons.pets,
                size: size * 0.6,
                color: PixPalTheme.primaryColor,
              ),
            ),
            if (showText) ...[
              const SizedBox(height: 8),
              // App Name
              Text(
                'PixPal',
                style: TextStyle(
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.bold,
                  color: PixPalTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              // Tagline
              Text(
                'Your AI Virtual Friend',
                style: TextStyle(
                  fontSize: size * 0.15,
                  color: PixPalTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PixPalLogoSmall extends StatelessWidget {
  final VoidCallback? onTap;

  const PixPalLogoSmall({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: PixPalTheme.primaryGradient,
          boxShadow: PixPalTheme.softShadow,
        ),
        child: const Icon(
          Icons.pets,
          size: 24,
          color: Colors.white,
        ),
      ),
    );
  }
}
