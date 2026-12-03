import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/offers/domain/offer.dart';
import 'package:malem/features/requests/domain/geo_distance.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/trades/domain/trade.dart';

const malabata = GeoLocation(lat: 35.7780, lng: -5.7870);
final now = DateTime(2026, 12, 1, 10);

ServiceRequest req({
  GeoLocation location = malabata,
  Trade trade = Trade.plumbing,
  Duration age = Duration.zero,
  RequestStatus status = RequestStatus.open,
}) {
  final created = now.subtract(age);
  return ServiceRequest(
    id: 'r',
    clientId: 'c',
    trade: trade,
    description: 'Fuite sous l’évier',
    address: 'Malabata',
    location: location,
    when: const WhenNow(),
    clientPrice: 200,
    status: status,
    createdAt: created,
    expiresAt: created.add(ServiceRequest.openDuration),
  );
}

bool visible(ServiceRequest r) => Matching.isVisible(
  request: r,
  artisanLocation: malabata,
  trades: const [Trade.plumbing],
  now: now,
);

void main() {
  group('distanceKm', () {
    test('même point : 0 km', () {
      expect(distanceKm(malabata, malabata), closeTo(0, 1e-9));
    });
    test('Tanger → Rabat ≈ 200 km', () {
      const rabat = GeoLocation(lat: 34.0209, lng: -6.8416);
      expect(distanceKm(malabata, rabat), inInclusiveRange(200, 225));
    });
    test('0,01° de latitude ≈ 1,1 km', () {
      const north = GeoLocation(lat: 35.7880, lng: -5.7870);
      expect(distanceKm(malabata, north), closeTo(1.11, 0.02));
    });
  });

  group('Matching (CLAUDE.md §6)', () {
    // ~3,3 km et ~8,9 km au nord de Malabata.
    const near = GeoLocation(lat: 35.8080, lng: -5.7870);
    const far = GeoLocation(lat: 35.8580, lng: -5.7870);

    test('moins de 5 km, bon métier : visible', () {
      expect(visible(req(location: near)), isTrue);
    });
    test('mauvais métier : invisible', () {
      expect(visible(req(trade: Trade.painting)), isFalse);
    });
    test('8,9 km : invisible au début, visible après 5 min sans réponse', () {
      expect(visible(req(location: far)), isFalse);
      expect(
        visible(req(location: far, age: const Duration(minutes: 5))),
        isTrue,
      );
    });
    test('plus de 30 minutes : expirée, invisible', () {
      expect(visible(req(age: const Duration(minutes: 30))), isFalse);
      expect(visible(req(age: const Duration(minutes: 20))), isTrue);
    });
    test('annulée : invisible', () {
      expect(visible(req(status: RequestStatus.cancelled)), isFalse);
    });
  });

  group('OfferRules', () {
    test('prix de départ : celui du client, sinon 150 DH', () {
      expect(OfferRules.initialPrice(250), 250);
      expect(OfferRules.initialPrice(null), 150);
    });
    test('−/+ par 10 DH, jamais sous 10 DH', () {
      expect(OfferRules.increase(200), 210);
      expect(OfferRules.decrease(200), 190);
      expect(OfferRules.decrease(10), 10);
    });
    test('raccourcis autour du prix client', () {
      expect(OfferRules.shortcuts(200), [200, 250, 300]);
      expect(OfferRules.shortcuts(null), [150, 200, 250]);
    });
    test('validation', () {
      expect(
        OfferRules.isValid(const OfferDraft(price: 200, etaMinutes: 30)),
        isTrue,
      );
      expect(
        OfferRules.isValid(const OfferDraft(price: 200, etaMinutes: 20)),
        isFalse,
      );
      expect(
        OfferRules.isValid(const OfferDraft(price: 0, etaMinutes: 30)),
        isFalse,
      );
      expect(
        OfferRules.isValid(
          OfferDraft(price: 200, etaMinutes: 30, message: 'x' * 201),
        ),
        isFalse,
      );
    });
  });
}
