import '../../requests/domain/service_request.dart';

/// Étapes du suivi affichées au client et à l'artisan (écran 4).
enum TrackingStep { accepted, onTheWay, onSite, done }

abstract final class MissionFlow {
  static TrackingStep? stepOf(RequestStatus s) => switch (s) {
    RequestStatus.assigned => TrackingStep.accepted,
    RequestStatus.onTheWay => TrackingStep.onTheWay,
    RequestStatus.onSite => TrackingStep.onSite,
    RequestStatus.done => TrackingStep.done,
    _ => null,
  };

  /// Statut suivant quand l'artisan appuie sur le bouton principal.
  static RequestStatus? nextForArtisan(RequestStatus s) => switch (s) {
    RequestStatus.assigned => RequestStatus.onTheWay,
    RequestStatus.onTheWay => RequestStatus.onSite, // avec le code de début
    RequestStatus.onSite => RequestStatus.done,
    _ => null,
  };

  /// Le client peut annuler tant que l'artisan n'est pas sur place.
  static bool clientCanCancel(RequestStatus s) =>
      s == RequestStatus.open ||
      s == RequestStatus.assigned ||
      s == RequestStatus.onTheWay;

  /// Mission en cours (pas encore terminée ni annulée).
  static bool isActive(RequestStatus s) =>
      s == RequestStatus.assigned ||
      s == RequestStatus.onTheWay ||
      s == RequestStatus.onSite;
}

/// Liens pour appeler, écrire sur WhatsApp ou ouvrir l'itinéraire.
abstract final class ContactLinks {
  static Uri call(String phoneE164) => Uri(scheme: 'tel', path: phoneE164);

  /// WhatsApp attend le numéro sans « + » ni espaces.
  static Uri whatsapp(String phoneE164, {String text = ''}) => Uri.https(
    'wa.me',
    '/${phoneE164.replaceAll(RegExp(r'[^0-9]'), '')}',
    text.isEmpty ? null : {'text': text},
  );

  static Uri directions(GeoLocation to) => Uri.https(
    'www.google.com',
    '/maps/dir/',
    {'api': '1', 'destination': '${to.lat},${to.lng}'},
  );
}
