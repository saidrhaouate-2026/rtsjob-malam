import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/map/data/nearby_repository.dart';
import 'package:malem/features/map/domain/nearby_artisan.dart';
import 'package:malem/features/map/presentation/map_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/chat/data/chat_repository.dart';
import 'package:malem/features/chat/domain/chat.dart';
import 'package:malem/features/chat/presentation/chat_providers.dart';
import 'package:malem/features/moderation/data/moderation_repository.dart';
import 'package:malem/features/moderation/domain/moderation.dart';
import 'package:malem/features/moderation/presentation/moderation_providers.dart';
import 'package:malem/features/offers/domain/offer.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

late InMemoryRequestRepository requests;
late InMemoryOfferRepository offers;
late InMemoryModerationRepository moderation;
late InMemoryChatRepository chats;
late DateTime now;

Offer offerFrom(
  String artisanId,
  String name,
  int price, {
  int eta = 30,
  int ratingSum = 0,
  int count = 0,
  bool verified = false,
}) => Offer(
  requestId: 'r1',
  artisanId: artisanId,
  artisanName: name,
  price: price,
  etaMinutes: eta,
  message: 'Message de $name',
  status: OfferStatus.pending,
  createdAt: now,
  artisanRatingSum: ratingSum,
  artisanRatingCount: count,
  artisanPhone: '+212622222222',
  artisanJobs: count,
  artisanVerified: verified,
  artisanLocation: const GeoLocation(lat: 35.7880, lng: -5.7870),
);

/// Sara (cliente) regarde sa demande r1.
Future<void> pumpClient(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  now = DateTime(2026, 12, 1, 10);
  final users = InMemoryUserRepository();
  await users.createProfile(
    const AppUser(
      uid: 'sara',
      role: UserRole.client,
      name: 'Sara',
      phone: '+212600000001',
      district: 'Malabata',
    ),
  );
  offers = InMemoryOfferRepository();
  requests = InMemoryRequestRepository(clock: () => now)..offers = offers;
  requests.addRequest(
    ServiceRequest(
      id: 'r1',
      clientId: 'sara',
      trade: Trade.plumbing,
      description: 'Fuite sous l’évier',
      address: 'Route de Rabat',
      location: const GeoLocation(lat: 35.7780, lng: -5.7870),
      when: const WhenNow(),
      clientPrice: 250,
      status: RequestStatus.open,
      createdAt: now,
      expiresAt: now.add(ServiceRequest.openDuration),
    ),
  );
  moderation = InMemoryModerationRepository();
  chats = InMemoryChatRepository(clock: () => now);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(signedInUid: 'sara'),
        ),
        userRepositoryProvider.overrideWithValue(users),
        requestRepositoryProvider.overrideWithValue(requests),
        offerRepositoryProvider.overrideWithValue(offers),
        artisanRepositoryProvider.overrideWithValue(
          InMemoryArtisanRepository(),
        ),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        clockProvider.overrideWithValue(() => now),
        moderationRepositoryProvider.overrideWithValue(moderation),
        chatRepositoryProvider.overrideWithValue(chats),
        // Youssef est « Disponible » (fiche publique), les autres hors ligne.
        nearbyArtisanRepositoryProvider.overrideWithValue(
          InMemoryNearbyArtisanRepository(const [
            NearbyArtisan(
              uid: 'youssef',
              firstName: 'Youssef',
              trades: [Trade.plumbing],
              location: GeoLocation(lat: 35.78, lng: -5.79),
            ),
          ]),
        ),
      ],
      child: const MalemApp(),
    ),
  );
  await settle(tester);
  await tap(tester, find.byKey(const Key('last-request')));
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await settle(tester);
  await tester.tap(f);
  await settle(tester);
}

void main() {
  testWidgets('question d’un artisan : la cliente la voit et répond', (
    tester,
  ) async {
    await pumpClient(tester);
    expect(find.byKey(const Key('chat-threads')), findsNothing);

    // Karim (sans offre) pose une question.
    await chats.send(
      const ChatThread(
        requestId: 'r1',
        artisanId: 'karim',
        clientId: 'sara',
        artisanName: 'Karim',
      ),
      from: 'karim',
      text: 'Quel modèle de robinet ?',
    );
    await settle(tester);
    expect(find.byKey(const Key('chat-threads')), findsOneWidget);
    expect(find.text('Questions des artisans'), findsOneWidget);
    expect(find.text('Quel modèle de robinet ?'), findsOneWidget);
    expect(find.text('Nouveau message'), findsOneWidget);

    await tap(tester, find.byKey(const Key('chat-karim')));
    expect(find.text('Discussion avec Karim'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('chat-input')),
      'Un mitigeur Grohe',
    );
    await settle(tester);
    await tap(tester, find.byKey(const Key('chat-send')));
    final key = InMemoryChatRepository.key('r1', 'karim');
    expect(chats.messages[key]!.last.from, 'sara');
    expect(chats.threads[key]!.lastFrom, 'sara');

    // Bouton « Message » sur une offre : discussion avec cet artisan.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Nouveau message'), findsNothing);
    offers.put(offerFrom('youssef', 'Youssef', 300));
    await settle(tester);
    await tap(tester, find.byKey(const Key('message-youssef')));
    expect(find.text('Discussion avec Youssef'), findsOneWidget);
    expect(find.byKey(const Key('chat-input')), findsOneWidget);
  });

  testWidgets('point vert / rouge ; reprendre une offre refusée', (
    tester,
  ) async {
    await pumpClient(tester);
    offers.put(offerFrom('youssef', 'Youssef', 300));
    offers.put(offerFrom('karim', 'Karim', 280));
    await settle(tester);
    expect(find.byKey(const Key('status-on-youssef')), findsOneWidget);
    expect(find.byKey(const Key('status-off-karim')), findsOneWidget);

    // Le client refuse Youssef, puis change d'avis.
    await tap(tester, find.byKey(const Key('decline-youssef')));
    expect(find.byKey(const Key('offer-youssef')), findsNothing);
    expect(find.text('Offres refusées (1)'), findsOneWidget);
    await tap(tester, find.text('Offres refusées (1)'));
    await tap(tester, find.byKey(const Key('reconsider-youssef')));
    expect(
      offers.offers[InMemoryOfferRepository.key('r1', 'youssef')]!.status,
      OfferStatus.pending,
    );
    expect(find.byKey(const Key('offer-youssef')), findsOneWidget);
    expect(find.byKey(const Key('declined-offers')), findsNothing);
  });

  testWidgets('le client propose son prix ; l’artisan accepte', (tester) async {
    await pumpClient(tester);
    offers.put(offerFrom('youssef', 'Youssef', 500));
    await settle(tester);

    await tap(tester, find.byKey(const Key('counter-youssef')));
    // Départ : le prix que le client avait proposé (250 DH).
    expect(find.byKey(const Key('counter-input')), findsOneWidget);
    expect(find.text('250'), findsOneWidget);
    await tap(tester, find.byKey(const Key('counter-plus')));
    expect(find.text('260'), findsOneWidget);
    // Pas plus cher que l'artisan.
    await tester.enterText(find.byKey(const Key('counter-input')), '500');
    await settle(tester);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('counter-send')))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('counter-input')), '350');
    await settle(tester);
    await tap(tester, find.byKey(const Key('counter-send')));

    final sent = offers.offers[InMemoryOfferRepository.key('r1', 'youssef')]!;
    expect(sent.counterPrice, 350);
    expect(sent.counterStatus, CounterStatus.pending);
    expect(sent.counterCount, 1);
    expect(
      find.text(
        'Votre proposition : 350 DH · en attente de la réponse de Youssef',
      ),
      findsOneWidget,
    );
    // Une seule proposition à la fois.
    expect(find.byKey(const Key('counter-youssef')), findsNothing);

    // L'artisan accepte : l'offre passe à 350 DH.
    offers.put(
      sent.withCounter(price: 350, counterStatus: CounterStatus.accepted),
    );
    await settle(tester);
    expect(find.text('Youssef a accepté votre prix.'), findsOneWidget);
    expect(find.text('350 DH'), findsWidgets);
    // Encore 2 propositions possibles.
    expect(find.byKey(const Key('counter-youssef')), findsOneWidget);
  });

  testWidgets('les offres arrivent en direct avec nom, note, distance, prix', (
    tester,
  ) async {
    await pumpClient(tester);
    expect(
      find.text('Les offres des artisans s\'afficheront ici.'),
      findsOneWidget,
    );

    offers.put(
      offerFrom(
        'youssef',
        'Youssef',
        250,
        ratingSum: 58,
        count: 12,
        verified: true,
      ),
    );
    await settle(tester);
    expect(find.text('Offres reçues (1)'), findsOneWidget);
    expect(find.text('Youssef'), findsOneWidget);
    expect(find.text('Vérifié'), findsOneWidget);
    expect(find.text('4,8 (12 avis)'), findsOneWidget); // 58 / 12 = 4,83
    expect(find.text('12 interventions'), findsOneWidget);
    expect(find.text('1,1 km · arrive en 30 min'), findsOneWidget);
    expect(find.text('«\u00A0Message de Youssef\u00A0»'), findsOneWidget);

    offers.put(offerFrom('karim', 'Karim', 220, eta: 15));
    await settle(tester);
    expect(find.text('Offres reçues (2)'), findsOneWidget);
    expect(find.text('Nouveau'), findsOneWidget);
  });

  testWidgets('refuser une offre la fait disparaître', (tester) async {
    await pumpClient(tester);
    offers.put(offerFrom('karim', 'Karim', 220));
    await settle(tester);
    await tap(tester, find.byKey(const Key('decline-karim')));
    expect(
      offers.offers[InMemoryOfferRepository.key('r1', 'karim')]!.status,
      OfferStatus.declined,
    );
    expect(find.byKey(const Key('offer-karim')), findsNothing);
  });

  testWidgets('accepter : demande attribuée, autres refusées, code affiché', (
    tester,
  ) async {
    await pumpClient(tester);
    offers
      ..put(offerFrom('youssef', 'Youssef', 250))
      ..put(offerFrom('karim', 'Karim', 220));
    await settle(tester);

    await tap(tester, find.byKey(const Key('accept-youssef')));
    expect(find.text('Accepter cette offre ?'), findsOneWidget);
    await tap(tester, find.byKey(const Key('confirm-accept')));

    final r = requests.requests['r1']!;
    expect(r.status, RequestStatus.assigned);
    expect(r.assignedArtisanId, 'youssef');
    expect(
      offers.offers[InMemoryOfferRepository.key('r1', 'youssef')]!.status,
      OfferStatus.accepted,
    );
    expect(
      offers.offers[InMemoryOfferRepository.key('r1', 'karim')]!.status,
      OfferStatus.declined,
    );
    final code = requests.startCodes['r1']!;
    expect(StartCode.isValid(code), isTrue);

    expect(find.byKey(const Key('assigned-section')), findsOneWidget);
    expect(find.text('Main-d\'œuvre'), findsOneWidget); // détail du prix
    expect(find.text('250 DH'), findsWidgets);
    expect(find.text(code.split('').join(' ')), findsOneWidget);
    expect(find.byKey(const Key('accept-karim')), findsNothing);
    // Annulation encore possible tant que l'artisan n'est pas sur place.
    expect(find.byKey(const Key('cancel-request')), findsOneWidget);
  });

  test('code de début : toujours 4 chiffres', () {
    for (var i = 0; i < 200; i++) {
      expect(StartCode.isValid(StartCode.generate()), isTrue);
    }
    expect(StartCode.isValid('12a4'), isFalse);
    expect(StartCode.isValid('123'), isFalse);
  });

  testWidgets('signaler puis bloquer un artisan depuis son offre', (
    tester,
  ) async {
    await pumpClient(tester);
    offers.put(offerFrom('karim', 'Karim', 220));
    await settle(tester);

    // Signaler : motif obligatoire, commentaire facultatif.
    await tap(tester, find.byKey(const Key('moderation-karim')));
    await tap(tester, find.byKey(const Key('menu-report')));
    expect(find.text('Pourquoi signalez-vous ?'), findsOneWidget);
    await tap(tester, find.byKey(const Key('reason-fraud')));
    await tester.enterText(
      find.byKey(const Key('report-comment')),
      'Prix différent au téléphone',
    );
    await tap(tester, find.byKey(const Key('send-report')));
    final r = moderation.reports.single;
    expect(r.targetUid, 'karim');
    expect(r.reason, ReportReason.fraud);
    expect(r.refId, 'r1');

    // Bloquer : l'offre disparaît.
    await tap(tester, find.byKey(const Key('moderation-karim')));
    await tap(tester, find.byKey(const Key('menu-block')));
    await tap(tester, find.byKey(const Key('confirm-block')));
    expect(moderation.blocks['sara']!.single.uid, 'karim');
    expect(find.byKey(const Key('offer-karim')), findsNothing);
  });
}
