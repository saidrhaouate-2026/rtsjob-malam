import '../../../l10n/generated/app_localizations.dart';
import '../data/auth_repository.dart';

extension AuthFailureText on AuthFailure {
  String message(AppLocalizations l10n) => switch (this) {
    AuthFailure.invalidPhone => l10n.errorInvalidPhone,
    AuthFailure.invalidCode => l10n.errorInvalidCode,
    AuthFailure.sessionExpired => l10n.errorSessionExpired,
    AuthFailure.tooManyRequests => l10n.errorTooManyRequests,
    AuthFailure.network => l10n.errorNetwork,
    AuthFailure.wrongPassword => l10n.errorWrongPassword,
    AuthFailure.weakPassword => l10n.errorWeakPassword,
    AuthFailure.requiresRecentLogin => l10n.errorRecentLogin,
    AuthFailure.cancelled || AuthFailure.unknown => l10n.errorUnknown,
  };
}
