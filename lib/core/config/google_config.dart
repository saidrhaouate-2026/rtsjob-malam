/// Réglages de « Continuer avec Google ».
abstract final class GoogleConfig {
  /// Identifiant public du client Web OAuth créé par Firebase quand la
  /// connexion Google est activée (Authentication → Sign-in method → Google →
  /// Web SDK configuration → Web client ID). Ce n'est pas une clé secrète :
  /// il est présent dans toutes les applications qui utilisent Google.
  static const _webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '310875083169-liqg2vnsq8ubu6u6gsb9rc0h5n99oe27.apps.googleusercontent.com',
  );

  static String? get webClientId => _webClientId.isEmpty ? null : _webClientId;
}
