/// Fond décoratif avec cercles et formes — style Dribbble/Pinterest.
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DecorativeBackground extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const DecorativeBackground({
    super.key,
    required this.child,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // Cercles décoratifs (IgnorePointer pour ne pas bloquer les taps)
        IgnorePointer(
          child: Stack(
            children: [
              Positioned(
                top: -80,
                right: -60,
                      child: _DecoCircle(
                  size: 200,
                  color: (isDark ? AppColors.blueGreen : AppColors.skyBlue)
                      .withOpacity(isDark ? 0.15 : 0.2),
                ),
              ),
              Positioned(
                top: 120,
                left: -40,
                child: _DecoCircle(
                  size: 120,
                  color: (isDark ? AppColors.honeyOrange : AppColors.honeyYellow)
                      .withOpacity(isDark ? 0.1 : 0.15),
                ),
              ),
              Positioned(
                bottom: 100,
                right: 20,
                child: _DecoCircle(
                  size: 80,
                  color: (isDark ? AppColors.skyBlue : AppColors.blueGreen)
                      .withOpacity(isDark ? 0.12 : 0.1),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DecoCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _DecoCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
