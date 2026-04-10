/// Palette "Honey & Blue" — couleurs fournies harmonisées.
/// fb8500, ffb703, 023047, 219ebc, 8ecae6
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Palette principale
  static const Color honeyOrange = Color(0xFFFB8500);
  static const Color honeyYellow = Color(0xFFFFB703);
  static const Color prussianBlue = Color(0xFF023047);
  static const Color blueGreen = Color(0xFF219EBC);
  static const Color skyBlue = Color(0xFF8ECAE6);

  // Couleurs dérivées
  static const Color honeyOrangeLight = Color(0xFFFFD166);
  static const Color prussianBlueLight = Color(0xFF034A6B);

  // --- Mode clair ---
  static const Color primary = prussianBlue;
  static const Color primaryLight = blueGreen;
  static const Color accent = honeyOrange;

  static const Color surfaceLight = Color(0xFFF0F7FA);
  static const Color cardLight = Colors.white;
  static const Color textPrimaryLight = prussianBlue;
  static const Color textSecondaryLight = Color(0xFF5A7A8C);
  static const Color borderLight = Color(0xFFD4E8F0);

  // --- Mode sombre ---
  static const Color surfaceDark = Color(0xFF011318);
  static const Color cardDark = Color(0xFF032D3C);
  static const Color cardDarkElevated = Color(0xFF054560);
  static const Color textPrimaryDark = skyBlue;
  static const Color textSecondaryDark = Color(0xFF8BB5C4);
  static const Color borderDark = Color(0xFF0F4C5C);

  // --- Dégradés ---
  static const LinearGradient gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [prussianBlue, blueGreen],
  );
  static const LinearGradient gradientAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [honeyOrange, honeyYellow],
  );
  static const LinearGradient gradientHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8F4F8),
      Color(0xFFD4EBF2),
      Color(0xFFF5FBFD),
    ],
  );
  static const LinearGradient gradientHeroDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF023047),
      Color(0xFF032D3C),
      Color(0xFF011318),
    ],
  );

  // Couleurs pour confettis / célébrations
  static const List<Color> celebrationColors = [
    honeyOrange,
    honeyYellow,
    blueGreen,
    skyBlue,
    prussianBlue,
  ];
}
