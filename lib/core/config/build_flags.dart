/// Options choisies au moment de fabriquer l'application.
abstract final class BuildFlags {
  /// Version de TEST : Firebase ne vérifie pas l'appareil (Play Integrity).
  /// Ne fonctionne qu'avec les numéros de test déclarés dans la console.
  /// Fabrication : flutter build apk --dart-define=MALEM_TEST_AUTH=true
  /// Ne JAMAIS publier une version fabriquée avec cette option.
  static const testAuth = bool.fromEnvironment('MALEM_TEST_AUTH');
}
