import 'package:flutter/widgets.dart';

/// Palette Hand (voir CLAUDE.md §3).
abstract final class AppColors {
  // Mode Client — thème clair
  static const clientBackground = Color(0xFFF6F4EF);
  static const clientText = Color(0xFF17211E);
  static const clientTextMuted = Color(0xFF5E6A66);
  static const clientAccent = Color(0xFF2563EB);
  static const clientSurface = Color(0xFFFFFFFF);
  static const clientBorder = Color(0xFFE6E1D6);

  // Mode Artisan — thème sombre
  static const artisanBackground = Color(0xFF121A18);
  static const artisanCard = Color(0xFF1D2724);
  static const artisanText = Color(0xFFF2EFE8);
  static const artisanTextMuted = Color(0xFF9AA6A1);
  static const artisanAccent = Color(0xFFF2A33A);
  static const artisanBorder = Color(0xFF2C3834);

  // Variantes quand on force le thème (réglage « Clair » / « Sombre ») :
  // l'accent est ajusté pour rester lisible sur le fond.
  static const clientAccentOnDark = Color(0xFF60A5FA);
  static const artisanAccentOnLight = Color(0xFFA65E06);

  // Commun
  static const danger = Color(0xFFC2412D);

  // Statut de l'artisan : vert = disponible, rouge = hors ligne.
  static const online = Color(0xFF22C55E);
  static const offline = Color(0xFFEF4444);
}

/// Rayons d'arrondi et tailles communes.
abstract final class AppSizes {
  static const radiusSmall = 14.0;
  static const radius = 16.0;
  static const radiusLarge = 18.0;

  /// Zone tactile minimale (accessibilité).
  static const minTouch = 48.0;
}
