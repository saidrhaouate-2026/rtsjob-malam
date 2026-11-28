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
  });

  final String requestId;
  final String artisanId;
  final String artisanName;
  final int price;
  final int etaMinutes;
  final String message;
  final OfferStatus status;
  final DateTime? createdAt;

  bool get isEditable => status == OfferStatus.pending;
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

  static bool isValid(OfferDraft d) =>
      d.price >= minPrice &&
      d.price <= maxPrice &&
      etaChoices.contains(d.etaMinutes) &&
      d.message.trim().length <= messageMax;
}
