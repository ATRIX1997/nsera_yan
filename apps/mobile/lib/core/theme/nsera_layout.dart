import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// Grille 8 px, rayons alignés sur [AppTheme] (cartes 12).
abstract final class NseraLayout {
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  /// Identique à `ThemeData.cardTheme` (Material 3).
  static const double cardRadius = 12;

  /// Marge bas des listes dans [NseraMainShell] ([extendBody] + barre flottante).
  static const double shellBottomContentInset = 104;

  static const Size ctaMinSize = Size(double.infinity, 52);

  /// Bouton principal aligné marque (écrans liste / auth / trajet).
  static ButtonStyle primaryCtaStyle() {
    return FilledButton.styleFrom(
      backgroundColor: BrandColors.primary,
      foregroundColor: Colors.white,
      minimumSize: ctaMinSize,
      padding: const EdgeInsets.symmetric(horizontal: space24, vertical: 14),
    );
  }
}
