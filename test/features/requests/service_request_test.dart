import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/trades/domain/trade.dart';

void main() {
  final now = DateTime(2026, 12, 1, 10, 0);
  const loc = GeoLocation(lat: 33.585, lng: -7.6326);

  group('RequestValidation', () {
    test('description', () {
      expect(RequestValidation.isValidDescription('Fuite'), isFalse);
      expect(RequestValidation.isValidDescription('Fuite sous évier'), isTrue);
      expect(RequestValidation.isValidDescription('x' * 501), isFalse);
    });

    test('prix : vide autorisé, sinon entre 10 et 100 000', () {
      expect(RequestValidation.isValidPriceInput(''), isTrue);
      expect(RequestValidation.isValidPriceInput('150'), isTrue);
      expect(RequestValidation.isValidPriceInput('0'), isFalse);
      expect(RequestValidation.isValidPriceInput('5'), isFalse);
      expect(RequestValidation.isValidPriceInput('100001'), isFalse);
      expect(RequestValidation.isValidPriceInput('abc'), isFalse);
      expect(RequestValidation.parsePrice(''), isNull);
      expect(RequestValidation.parsePrice(' 200 '), 200);
    });

    test('planification : au moins 30 min, au plus 30 jours', () {
      expect(
        RequestValidation.isValidSchedule(
          now.add(const Duration(minutes: 10)),
          now,
        ),
        isFalse,
      );
      expect(
        RequestValidation.isValidSchedule(
          now.add(const Duration(hours: 2)),
          now,
        ),
        isTrue,
      );
      expect(
        RequestValidation.isValidSchedule(
          now.add(const Duration(days: 31)),
          now,
        ),
        isFalse,
      );
    });
  });

  test('toFirestore : champs conformes au modèle de données', () {
    final map = RequestDraft(
      trade: Trade.plumbing,
      description: '  Fuite sous l’évier  ',
      address: ' 12 rue X, Malabata ',
      location: loc,
      when: const WhenNow(),
      clientPrice: 150,
    ).toFirestore(clientId: 'u1');

    expect(map['clientId'], 'u1');
    expect(map['trade'], 'plomberie');
    expect(map['description'], 'Fuite sous l’évier');
    expect(map['address'], '12 rue X, Malabata');
    expect(map['when'], 'now');
    expect(map['clientPrice'], 150);
    expect(map['status'], 'open');
    expect(map['photos'], isEmpty);
    expect(map['startCode'], isNull);
    expect(
      map.containsKey('expiresAt'),
      isFalse,
    ); // calculé : createdAt + 15 min
    final location = map['location']! as Map;
    expect(location['geohash'], hasLength(9));
    expect(location['lat'], 33.585);
  });

  test('quand : maintenant / aujourd’hui / planifié', () {
    expect(const WhenToday().toFirestore(), 'today');
    final at = DateTime(2026, 12, 2, 15);
    expect(WhenScheduled(at).toFirestore(), {'scheduledAt': at});
    expect(RequestWhen.fromFirestore('today'), isA<WhenToday>());
    expect(
      RequestWhen.fromFirestore(null, scheduledAt: at),
      isA<WhenScheduled>(),
    );
    expect(RequestWhen.fromFirestore('now'), isA<WhenNow>());
  });

  test('statuts Firestore', () {
    expect(RequestStatus.onTheWay.id, 'on_the_way');
    expect(RequestStatus.fromId('on_site'), RequestStatus.onSite);
    expect(RequestStatus.fromId('???'), RequestStatus.open);
  });

  test('expiration après 15 minutes', () {
    final r = ServiceRequest(
      id: 'r',
      clientId: 'u',
      trade: Trade.painting,
      description: 'Peindre un salon',
      address: 'Malabata',
      location: loc,
      when: const WhenToday(),
      clientPrice: null,
      status: RequestStatus.open,
      expiresAt: now.add(ServiceRequest.openDuration),
    );
    expect(r.acceptsOffers(now.add(const Duration(minutes: 14))), isTrue);
    expect(r.acceptsOffers(now.add(const Duration(minutes: 15))), isFalse);
  });
}
