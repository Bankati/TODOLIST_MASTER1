/// Illustrations personnalisées pour les états vides — design professionnel.
/// Remplacent les icônes génériques par des compositions visuelles.
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class EmptyStateIllustration extends StatelessWidget {
  final bool hasFilters;
  final double size;

  const EmptyStateIllustration({
    super.key,
    this.hasFilters = false,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _EmptyStatePainter(
        hasFilters: hasFilters,
        isDark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
  }
}

class _EmptyStatePainter extends CustomPainter {
  final bool hasFilters;
  final bool isDark;

  _EmptyStatePainter({required this.hasFilters, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final primary = isDark ? AppColors.primaryLight : AppColors.primary;
    final secondary = AppColors.accent.withOpacity(0.8);
    final muted = isDark ? Colors.white24 : Colors.black12;

    if (hasFilters) {
      _drawSearchEmpty(canvas, size, primary, muted);
    } else {
      _drawTaskEmpty(canvas, size, primary, secondary, muted);
    }
  }

  void _drawTaskEmpty(Canvas canvas, Size size, Color primary, Color secondary, Color muted) {
    final center = Offset(size.width / 2, size.height / 2);

    // Cercles de fond (palette Honey & Blue)
    final bgPaint = Paint()
      ..color = AppColors.skyBlue.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.42, bgPaint);

    final innerPaint = Paint()
      ..color = AppColors.blueGreen.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.3, innerPaint);

    // Checkmark stylisé avec dégradé visuel (orange/miel)
    final checkPath = Path();
    checkPath.moveTo(center.dx - 38, center.dy);
    checkPath.lineTo(center.dx - 8, center.dy + 28);
    checkPath.lineTo(center.dx + 42, center.dy - 32);
    final checkPaint = Paint()
      ..color = AppColors.honeyOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);

    // Éléments décoratifs (palette)
    _drawDot(canvas, Offset(center.dx - 52, center.dy - 52), AppColors.honeyYellow, 7);
    _drawDot(canvas, Offset(center.dx + 58, center.dy + 42), muted, 5);
    _drawDot(canvas, Offset(center.dx + 48, center.dy - 58), AppColors.blueGreen.withOpacity(0.5), 6);
  }

  void _drawSearchEmpty(Canvas canvas, Size size, Color primary, Color muted) {
    final center = Offset(size.width / 2, size.height / 2);

    final bgPaint = Paint()
      ..color = primary.withOpacity(0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.4, bgPaint);

    // Loupe
    final circleCenter = Offset(center.dx - 15, center.dy - 15);
    final circlePaint = Paint()
      ..color = primary.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(circleCenter, 25, circlePaint);

    final handlePath = Path();
    handlePath.moveTo(circleCenter.dx + 18, circleCenter.dy + 18);
    handlePath.lineTo(circleCenter.dx + 40, circleCenter.dy + 40);
    canvas.drawPath(handlePath, circlePaint);

    _drawDot(canvas, Offset(center.dx + 50, center.dy - 45), muted, 5);
    _drawDot(canvas, Offset(center.dx - 55, center.dy + 50), primary.withOpacity(0.3), 4);
  }

  void _drawDot(Canvas canvas, Offset pos, Color color, double radius) {
    canvas.drawCircle(pos, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
