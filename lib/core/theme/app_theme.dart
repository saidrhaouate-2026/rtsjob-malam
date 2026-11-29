import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Polices : Space Grotesk (titres), Inter (texte), Cairo pour l'arabe.
abstract final class AppFonts {
  static const heading = 'SpaceGrotesk';
  static const body = 'Inter';

  /// Utilisée automatiquement pour les caractères absents des polices latines
  /// (donc tout le texte arabe).
  static const fallback = ['Cairo'];
}

abstract final class AppTheme {
  /// Thème clair du mode Client.
  static ThemeData client() => _build(
    brightness: Brightness.light,
    background: AppColors.clientBackground,
    surface: AppColors.clientSurface,
    text: AppColors.clientText,
    textMuted: AppColors.clientTextMuted,
    accent: AppColors.clientAccent,
    onAccent: Colors.white,
    border: AppColors.clientBorder,
  );

  /// Thème sombre du mode Artisan.
  static ThemeData artisan() => _build(
    brightness: Brightness.dark,
    background: AppColors.artisanBackground,
    surface: AppColors.artisanCard,
    text: AppColors.artisanText,
    textMuted: AppColors.artisanTextMuted,
    accent: AppColors.artisanAccent,
    onAccent: AppColors.artisanBackground,
    border: AppColors.artisanBorder,
  );

  /// Mode client en thème sombre (réglage « Sombre »).
  static ThemeData clientDark() => _build(
    brightness: Brightness.dark,
    background: AppColors.artisanBackground,
    surface: AppColors.artisanCard,
    text: AppColors.artisanText,
    textMuted: AppColors.artisanTextMuted,
    accent: AppColors.clientAccentOnDark,
    onAccent: AppColors.artisanBackground,
    border: AppColors.artisanBorder,
  );

  /// Mode artisan en thème clair (réglage « Clair »).
  static ThemeData artisanLight() => _build(
    brightness: Brightness.light,
    background: AppColors.clientBackground,
    surface: AppColors.clientSurface,
    text: AppColors.clientText,
    textMuted: AppColors.clientTextMuted,
    accent: AppColors.artisanAccentOnLight,
    onAccent: Colors.white,
    border: AppColors.clientBorder,
  );

  /// Thème à utiliser selon le mode (client / artisan) et le réglage.
  static ThemeData forMode({required bool artisan, required bool? dark}) {
    final isDark = dark ?? artisan;
    if (artisan) return isDark ? AppTheme.artisan() : artisanLight();
    return isDark ? clientDark() : client();
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color textMuted,
    required Color accent,
    required Color onAccent,
    required Color border,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      error: AppColors.danger,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: textMuted,
      outline: border,
      outlineVariant: border,
    );

    final base = ThemeData(brightness: brightness).textTheme;
    final textTheme = base
        .apply(
          fontFamily: AppFonts.body,
          fontFamilyFallback: AppFonts.fallback,
          bodyColor: text,
          displayColor: text,
        )
        .copyWith(
          displaySmall: _heading(base.displaySmall, text, 32),
          headlineMedium: _heading(base.headlineMedium, text, 26),
          headlineSmall: _heading(base.headlineSmall, text, 22),
          titleLarge: _heading(base.titleLarge, text, 19),
          titleMedium: _heading(base.titleMedium, text, 16),
        );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
    );
    const buttonSize = Size(AppSizes.minTouch, AppSizes.minTouch + 4);
    const buttonText = TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontWeight: FontWeight.w600,
      fontSize: 15,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          side: BorderSide(color: border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          minimumSize: buttonSize,
          shape: roundedShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: buttonSize,
          shape: roundedShape,
          side: BorderSide(color: border),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          minimumSize: buttonSize,
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onAccent : textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : border,
        ),
        trackOutlineColor: WidgetStatePropertyAll(border),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusLarge),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        ),
      ),
    );
  }

  static TextStyle _heading(TextStyle? base, Color color, double size) =>
      (base ?? const TextStyle()).copyWith(
        fontFamily: AppFonts.heading,
        fontFamilyFallback: AppFonts.fallback,
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.2,
      );
}
