import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/offers/domain/offer.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/reviews/domain/review.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:malem/features/tracking/presentation/tracking_providers.dart';
import 'package:material_ui/material_ui.dart';

late InMemoryArtisanRepository artisans;
late InMemoryRequestRepository requests;
late InMemoryOfferRepository offers;
late InMemoryReviewRepository reviews;
late DateTime now;
late String code;

/// Une mission r1 déjà acceptée : Sara (cliente) a choisi Youssef à 300 DH.
Future<void> pumpAs(WidgetTester tester, String uid) async {
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  now = DateTime(2026, 12, 1, 10);
  artisans = InMemoryArtisanRepository()
    ..put(
      ArtisanProfile(
        uid: 'youssef',
        trades: const [Trade.plumbing],
        status: ArtisanStatus.approved,
        online: true,
        ratingSum: 9,
        ratingCount: 2,
        jobsCount: 2,
      ),
    );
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
  await users.createProfile(
    const AppUser(
      uid: 'youssef',
      role: UserRole.artisan,
      name: 'Youssef',
      phone: '+212622222222',
      district: 'Malabata',
    ),
  );
  offers = InMemoryOfferRepository();
  requests = InMemoryRequestRepository(clock: () => now)
    ..offers = offers
    ..artisans = artisans;
  reviews = InMemoryReviewRepository(artisans: artisans);
  final r = ServiceRequest(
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
  );
  requests.addRequest(r);
  final offer = Offer(
    requestId: 'r1',
    artisanId: 'youssef',
    artisanName: 'Youssef',
    price: 300,
    etaMinutes: 30,
    message: '',
    status: OfferStatus.pending,
    artisanPhone: '+212622222222',
  );
  offers.put(offer);
  code = await requests.acceptOffer(r, offer, clientPhone: '+212600000001');

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(signedInUid: uid),
        ),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        requestRepositoryProvider.overrideWithValue(requests),
        offerRepositoryProvider.overrideWithValue(offers),
        reviewRepositoryProvider.overrideWithValue(reviews),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        clockProvider.overrideWithValue(() => now),
        trackingMapBuilderProvider.overrideWithValue(placeholderTrackingMap),
      ],
      child: const MalemApp(),
    ),
  );
  await settle(tester);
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
  testWidgets('artisan : en route → code (faux puis bon) → terminé → note', (
    tester,
  ) async {
    await pumpAs(tester, 'youssef');
    await tap(tester, find.byKey(const Key('open-mission-r1')));
    expect(find.text('Mission'), findsOneWidget);
    expect(find.byKey(const Key('directions')), findsOneWidget);
    expect(find.text('Main-d\'œuvre'), findsOneWidget);
    expect(find.text('300 DH'), findsWidgets);

    await tap(tester, find.byKey(const Key('on-the-way')));
    expect(requests.requests['r1']!.status, RequestStatus.onTheWay);
    // En route : la position est partagée avec le client.
    expect(find.byKey(const Key('sharing-position')), findsOneWidget);
    expect(requests.positions['r1']!.location, FakeLocationService.malabata);

    // Mauvais code : refusé.
    await tap(tester, find.byKey(const Key('arrived')));
    await tester.enterText(find.byKey(const Key('code-input')), '0000');
    await settle(tester);
    await tap(tester, find.byKey(const Key('confirm-code')));
    expect(
      find.text('Code incorrect. Vérifiez avec le client.'),
      findsOneWidget,
    );
    expect(requests.requests['r1']!.status, RequestStatus.onTheWay);

    // Bon code.
    await tap(tester, find.byKey(const Key('arrived')));
    await tester.enterText(find.byKey(const Key('code-input')), code);
    await settle(tester);
    await tap(tester, find.byKey(const Key('confirm-code')));
    expect(requests.requests['r1']!.status, RequestStatus.onSite);

    await tap(tester, find.byKey(const Key('finish')));
    expect(find.text('L\'intervention est terminée ?'), findsOneWidget);
    await tap(tester, find.byKey(const Key('confirm-finish')));
    expect(requests.requests['r1']!.status, RequestStatus.done);
    expect(artisans.artisans['youssef']!.jobsCount, 3);

    // L'artisan note la cliente.
    await tap(tester, find.byKey(const Key('star-5')));
    await tap(tester, find.byKey(const Key('send-review')));
    expect(reviews.reviews[Review.idFor('r1', 'youssef')]!.toUid, 'sara');
    expect(find.text('Merci pour votre note !'), findsOneWidget);

    // Retour : gains et interventions du jour.
    await tap(tester, find.byType(BackButton));
    expect(find.text('300 DH'), findsWidgets);
  });

  testWidgets(
    'client : suivi en direct, code visible, puis note de l’artisan',
    (tester) async {
      await pumpAs(tester, 'sara');
      await tap(tester, find.byKey(const Key('last-request')));
      expect(find.byKey(const Key('step-0-on')), findsOneWidget);
      expect(find.byKey(const Key('step-1-off')), findsOneWidget);
      expect(find.text(code.split('').join(' ')), findsOneWidget);
      expect(find.byKey(const Key('call-button')), findsOneWidget);
      expect(find.byKey(const Key('cancel-request')), findsOneWidget);

      await requests.markOnTheWay('r1');
      await settle(tester);
      expect(find.text('Youssef est en route'), findsOneWidget);
      expect(find.byKey(const Key('step-1-on')), findsOneWidget);
      expect(find.byKey(const Key('waiting-position')), findsOneWidget);

      // L'artisan partage sa position : carte, distance, mise à jour.
      await requests.shareArtisanPosition(
        'r1',
        const GeoLocation(lat: 35.79, lng: -5.787),
      );
      await settle(tester);
      expect(find.byKey(const Key('live-tracking')), findsOneWidget);
      expect(find.byKey(const Key('tracking-map-placeholder')), findsOneWidget);
      expect(find.textContaining("L'artisan est à"), findsOneWidget);

      await requests.arriveWithCode('r1', code);
      await settle(tester);
      expect(find.text('Youssef est sur place'), findsOneWidget);
      expect(find.byKey(const Key('start-code')), findsNothing);
      expect(find.byKey(const Key('cancel-request')), findsNothing);

      await requests.markDone('r1', artisanId: 'youssef');
      await settle(tester);
      expect(find.text('Intervention terminée'), findsOneWidget);
      expect(find.text('Notez Youssef'), findsOneWidget);

      await tap(tester, find.byKey(const Key('star-4')));
      await tester.enterText(
        find.byKey(const Key('review-comment')),
        'Rapide et propre',
      );
      await tap(tester, find.byKey(const Key('send-review')));
      final a = artisans.artisans['youssef']!;
      expect(a.ratingCount, 3);
      expect(a.ratingSum, 13);
      expect(find.text('Merci pour votre note !'), findsOneWidget);
    },
  );
}
