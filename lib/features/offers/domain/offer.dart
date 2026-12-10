import 'dart:math';

import '../../requests/domain/service_request.dart';

enum OfferStatus {
  pending,
  accepted,
  declined,
  withdrawn;

  static OfferStatus fromId(Object? v) => OfferStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => OfferStatus.pending,
  );
}

/// Réponse de l'artisan au prix proposé par le client.
enum CounterStatus {
  none,
  pending,
  accepted,
  declined;

  static CounterStatus fromId(Object? v) => CounterStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => CounterStatus.none,
  );
}

/// Offre d'un artisan (`requests/{requestId}/offers/{artisanId}`).
/// L'identifiant du document = celui de l'artisan : une seule offre par demande.
class Offer {
  const Offer({
    required this.requestId,
    required this.artisanId,
    required this.artisanName,
    required this.price,
    required this.etaMinutes,
    required this.message,
    required this.status,
    this.createdAt,
    this.artisanRatingSum = 0,
    this.artisanRatingCount = 0,
    this.artisanPhone = '',
    this.artisanPhoto,
    this.artisanJobs = 0,
    this.artisanVerified = false,
    this.artisanLocation,
    this.counterPrice,
    this.counterStatus = CounterStatus.none,
    this.counterCount = 0,
  });

  final String requestId;
  final String artisanId;
  final String artisanName;
  final int price;
  final int etaMinutes;
  final String message;
  final OfferStatus status;
  final DateTime? createdAt;

  // Copie de la fiche artisan au moment de l'offre (vérifiée par les règles
  // de sécurité) : le client voit la note, l'expérience et la distance.
  final int artisanRatingSum;
  final int artisanRatingCount;

  /// Téléphone de l'artisan (affiché au client une fois l'offre acceptée).
  final String artisanPhone;

  /// Photo de profil de l'artisan (chemin Storage), si elle existe.
  final String? artisanPhoto;

  /// Note moyenne sur 5 (0 si aucun avis).
  double get artisanRating =>
      artisanRatingCount == 0 ? 0 : artisanRatingSum / artisanRatingCount;
  final int artisanJobs;
  final bool artisanVerified;
  final GeoLocation? artisanLocation;

  /// Dernier prix proposé par le client (contre-proposition), s'il y en a un.
  final int? counterPrice;
  final CounterStatus counterStatus;

  /// Nombre de propositions déjà faites par le client sur cette offre.
  final int counterCount;

  bool get isEditable => status == OfferStatus.pending;

  /// Le client attend la réponse de l'artisan à son prix.
  bool get hasPendingCounter =>
      isEditable &&
      counterStatus == CounterStatus.pending &&
      counterPrice != null;

  /// Le client peut-il proposer un (autre) prix ?
  bool get canCounter =>
      isEditable &&
      counterStatus != CounterStatus.pending &&
      counterCount < OfferRules.maxCounters &&
      price > OfferRules.minPrice;

  int get countersLeft =>
      (OfferRules.maxCounters - counterCount).clamp(0, OfferRules.maxCounters);

  Offer withStatus(OfferStatus s) => Offer(
    requestId: requestId,
    artisanId: artisanId,
    artisanName: artisanName,
    price: price,
    etaMinutes: etaMinutes,
    message: message,
    status: s,
    createdAt: createdAt,
    artisanRatingSum: artisanRatingSum,
    artisanRatingCount: artisanRatingCount,
    artisanPhone: artisanPhone,
    artisanPhoto: artisanPhoto,
    artisanJobs: artisanJobs,
    artisanVerified: artisanVerified,
    artisanLocation: artisanLocation,
    counterPrice: counterPrice,
    counterStatus: counterStatus,
    counterCount: counterCount,
  );

  /// Copie avec une contre-proposition modifiée (et éventuellement le prix).
  Offer withCounter({
    int? price,
    int? counterPrice,
    required CounterStatus counterStatus,
    int? counterCount,
  }) => Offer(
    requestId: requestId,
    artisanId: artisanId,
    artisanName: artisanName,
    price: price ?? this.price,
    etaMinutes: etaMinutes,
    message: message,
    status: status,
    createdAt: createdAt,
    artisanRatingSum: artisanRatingSum,
    artisanRatingCount: artisanRatingCount,
    artisanPhone: artisanPhone,
    artisanPhoto: artisanPhoto,
    artisanJobs: artisanJobs,
    artisanVerified: artisanVerified,
    artisanLocation: artisanLocation,
    counterPrice: counterPrice ?? this.counterPrice,
    counterStatus: counterStatus,
    counterCount: counterCount ?? this.counterCount,
  );
}

/// Code de début à 4 chiffres : donné par le client à l'artisan à son arrivée.
abstract final class StartCode {
  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return r.nextInt(10000).toString().padLeft(4, '0');
  }

  static bool isValid(String code) => RegExp(r'^[0-9]{4}$').hasMatch(code);
}

/// Ce que l'artisan remplit.
class OfferDraft {
  const OfferDraft({
    required this.price,
    required this.etaMinutes,
    this.message = '',
  });

  final int price;
  final int etaMinutes;
  final String message;
}

abstract final class OfferRules {
  static const step = 10;
  static const minPrice = 10;
  static const maxPrice = 100000;
  static const etaChoices = [15, 30, 45, 60];
  static const messageMax = 200;

  /// Prix de départ : celui du client s'il en a proposé un, sinon 150 DH.
  static int initialPrice(int? clientPrice) => clientPrice ?? 150;

  static int increase(int price) => (price + step).clamp(minPrice, maxPrice);
  static int decrease(int price) => (price - step).clamp(minPrice, maxPrice);

  /// Raccourcis proposés autour du prix du client.
  static List<int> shortcuts(int? clientPrice) {
    final base = clientPrice ?? 150;
    return {
      base,
      base + 50,
      base + 100,
    }.where((p) => p >= minPrice && p <= maxPrice).toList();
  }

  /// Le client peut proposer son prix 3 fois au plus par offre.
  static const maxCounters = 3;

  /// Prix de départ de la contre-proposition : celui que le client avait
  /// proposé s'il est plus bas, sinon environ 20 % de moins (arrondi à 10 DH).
  static int initialCounter(int offerPrice, int? clientPrice) {
    if (clientPrice != null && isValidCounter(clientPrice, offerPrice)) {
      return clientPrice;
    }
    final p = (offerPrice * 0.8 / step).floor() * step;
    return p.clamp(minPrice, max(minPrice, offerPrice - 1));
  }

  /// Une contre-proposition doit être plus basse que le prix de l'artisan.
  static bool isValidCounter(int counter, int offerPrice) =>
      counter >= minPrice && counter < offerPrice;

  static bool isValid(OfferDraft d) =>
      d.price >= minPrice &&
      d.price <= maxPrice &&
      etaChoices.contains(d.etaMinutes) &&
      d.message.trim().length <= messageMax;
}
