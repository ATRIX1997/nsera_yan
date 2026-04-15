import 'package:flutter/material.dart';

/// Palette alignée sur le thème N'Sera (Material 3, seed bleu) — logo vectoriel & dégradés.
abstract final class BrandColors {
  /// Cœur de marque (identique à l’ancien seed du thème).
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDeep = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF5E92F3);

  /// Accent « confiance / présence » (complémentaire au bleu).
  static const Color accent = Color(0xFF00838F);
  static const Color accentBright = Color(0xFF26C6DA);

  static const Color glowLight = Color(0xFFE8F4FC);
  static const Color glowDark = Color(0xFF102A43);

  /// Dégradé d’accueil (clair).
  static const List<Color> launchGradientLight = [
    Color(0xFF0D47A1),
    Color(0xFF1565C0),
    Color(0xFF00838F),
  ];

  /// Dégradé d’accueil (sombre).
  static const List<Color> launchGradientDark = [
    Color(0xFF051320),
    Color(0xFF0D3B66),
    Color(0xFF004D5C),
  ];
}
