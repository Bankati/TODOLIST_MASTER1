/// Overlay de célébration (confettis) lors de la complétion d'une tâche.
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CelebrationOverlay extends StatefulWidget {
  final VoidCallback onComplete;

  const CelebrationOverlay({super.key, required this.onComplete});

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> {
  late ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: const Duration(milliseconds: 1500));
    _controller.play();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        _controller.dispose();
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: ConfettiWidget(
        confettiController: _controller,
        blastDirectionality: BlastDirectionality.explosive,
        maxBlastForce: 25,
        minBlastForce: 12,
        emissionFrequency: 0.06,
        numberOfParticles: 25,
        gravity: 0.15,
        colors: AppColors.celebrationColors,
        shouldLoop: false,
      ),
    );
  }
}
