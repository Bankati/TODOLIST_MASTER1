/// Carte de bienvenue — citation motivante et design premium.
/// Donne une touche personnelle et engageante à l'accueil.
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';

class WelcomeCard extends StatelessWidget {
  final String? displayName;

  const WelcomeCard({super.key, this.displayName});

  static const List<String> _quotes = [
    'Chaque tâche accomplie est une victoire.',
    'Un pas à la fois, vous y arriverez.',
    'La productivité commence par une seule action.',
    'Organisez votre journée, maîtrisez votre vie.',
  ];

  String get _randomQuote {
    final index = DateTime.now().millisecond % _quotes.length;
    return _quotes[index];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.blueGreen.withOpacity(0.25),
                  AppColors.honeyOrange.withOpacity(0.15),
                ]
              : [
                  AppColors.skyBlue.withOpacity(0.3),
                  AppColors.honeyYellow.withOpacity(0.2),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isDark ? AppColors.skyBlue : AppColors.blueGreen)
              .withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.primary).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppColors.gradientAccent,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.honeyOrange.withOpacity(0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName != null && displayName!.isNotEmpty
                      ? 'Bienvenue, $displayName !'
                      : 'Bienvenue !',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  _randomQuote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOut);
  }
}
