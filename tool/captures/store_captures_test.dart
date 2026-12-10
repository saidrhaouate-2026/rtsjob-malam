// Captures d'écran du Play Store en arabe, faites sans téléphone.
// Lancement : flutter test tool/captures --update-goldens
// Les images arrivent dans tool/captures/out/ (1030 × 1830).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/core/router/app_router.dart';
import 'package:malem/core/settings/app_settings.dart';
import 'package:malem/features/admin/presentation/admin_providers.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/map/data/nearby_repository.dart';
import 'package:malem/features/map/domain/nearby_artisan.dart';
import 'package:malem/features/map/presentation/map_placeholder.dart';
import 'package:malem/features/map/presentation/map_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/offers/domain/offer.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

const client = 'uid-+212600000001';
const artisan = 'uid-+212622222222';

Future<void> loadFonts() async {
  Future<void> font(String family, String path) async {
    final loader = FontLoader(family)
      ..addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    await loader.load();
  }

  await font('SpaceGrotesk', 'assets/fonts/SpaceGrotesk.ttf');
  await font('Inter', 'assets/fonts/Inter.ttf');
  await font('Cairo', 'assets/fonts/Cairo.ttf');
  await font(
    'MaterialIcons',
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

Future<ProviderContainer> pumpDemo(WidgetTester tester, String uid) async {
  tester.view.physicalSize = const Size(1030, 1830);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final now = DateTime.now();
  final artisans = InMemoryArtisanRepository();
  final requests = InMemoryRequestRepository();
  final offers = InMemoryOfferRepository();
  requests
    ..offers = offers
    ..artisans = artisans;
  final users = InMemoryUserRepository(artisans: artisans, autoApprove: true);
  await users.createProfile(
    const AppUser(
      uid: client,
      role: UserRole.client,
      name: 'سعيد الإدريسي',
      phone: '+212600000001',
      district: 'ملاباطا',
    ),
  );
  await users.createProfile(
    const AppUser(
      uid: artisan,
      role: UserRole.artisan,
      name: 'يوسف العمراني',
      phone: '+212622222222',
      district: 'بني مكادة',
    ),
    trades: const [Trade.plumbing],
  );
  artisans.put(
    ArtisanProfile(
      uid: artisan,
      trades: const [Trade.plumbing, Trade.electricity],
      status: ArtisanStatus.approved,
      online: true,
      location: const GeoLocation(lat: 35.7820, lng: -5.7900),
      ratingSum: 110,
      ratingCount: 23,
      jobsCount: 41,
      verifiedCin: true,
    ),
  );
  ServiceRequest req(
    String id,
    String clientId,
    Trade trade,
    String text,
    String address,
    int? price,
    GeoLocation loc,
  ) => ServiceRequest(
    id: id,
    clientId: clientId,
    trade: trade,
    description: text,
    address: address,
    location: loc,
    when: const WhenNow(),
    clientPrice: price,
    status: RequestStatus.open,
    createdAt: now,
    expiresAt: now.add(ServiceRequest.openDuration),
  );
  requests
    ..addRequest(
      req(
        'r-fuite',
        'autre-client',
        Trade.plumbing,
        'تسرب الماء تحت مغسلة المطبخ، الماء كيسيل بلا توقف.',
        'زنقة الأمل، ملاباطا',
        200,
        const GeoLocation(lat: 35.7795, lng: -5.7850),
      ),
    )
    ..addRequest(
      req(
        'r-courant',
        'autre-client-2',
        Trade.electricity,
        'ما كاينش الضو فالصالون من الصباح.',
        'شارع باريس، وسط المدينة',
        null,
        const GeoLocation(lat: 35.7700, lng: -5.8100),
      ),
    )
    ..addRequest(
      req(
        'r-client',
        client,
        Trade.plumbing,
        'تسرب الماء فالكوزينة',
        'طريق الرباط، طنجة',
        250,
        const GeoLocation(lat: 35.7780, lng: -5.7870),
      ),
    );
  offers
    ..put(
      Offer(
        requestId: 'r-client',
        artisanId: 'youssef',
        artisanName: 'يوسف العمراني',
        price: 250,
        etaMinutes: 30,
        message: 'عندي القطع، نقدر نجي دابا.',
        status: OfferStatus.pending,
        createdAt: now,
        artisanRatingSum: 110,
        artisanRatingCount: 23,
        artisanPhone: '+212622222222',
        artisanJobs: 41,
        artisanVerified: true,
        artisanLocation: const GeoLocation(lat: 35.7920, lng: -5.7870),
      ),
    )
    ..put(
      Offer(
        requestId: 'r-client',
        artisanId: 'karim',
        artisanName: 'كريم بنعلي',
        price: 220,
        etaMinutes: 45,
        message: '',
        status: OfferStatus.pending,
        createdAt: now,
        artisanRatingSum: 27,
        artisanRatingCount: 6,
        artisanJobs: 9,
        artisanLocation: const GeoLocation(lat: 35.7600, lng: -5.8000),
      ),
    );
  // Mission déjà acceptée pour l'artisan de démo.
  final mission = req(
    'r-mission',
    'client-mission',
    Trade.plumbing,
    'سخان الماء كيسيل فالحمام',
    'شارع محمد السادس، ملاباطا',
    200,
    const GeoLocation(lat: 35.7800, lng: -5.7820),
  );
  requests.addRequest(mission);
  final missionOffer = Offer(
    requestId: 'r-mission',
    artisanId: artisan,
    artisanName: 'يوسف العمراني',
    price: 220,
    etaMinutes: 30,
    message: '',
    status: OfferStatus.pending,
  );
  offers.put(missionOffer);
  requests.acceptOffer(mission, missionOffer, clientPhone: '+212600000009');

  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(signedInUid: uid),
      ),
      settingsStoreProvider.overrideWithValue(
        MemorySettingsStore()..write('locale', 'ar'),
      ),
      userRepositoryProvider.overrideWithValue(users),
      adminRepositoryProvider.overrideWithValue(
        InMemoryAdminRepository(
          users: users,
          artisans: artisans,
          requests: requests,
        ),
      ),
      requestRepositoryProvider.overrideWithValue(requests),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
      mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
      mediaStorageProvider.overrideWithValue(InMemoryMediaStorage()),
      artisanRepositoryProvider.overrideWithValue(artisans),
      offerRepositoryProvider.overrideWithValue(offers),
      reviewRepositoryProvider.overrideWithValue(
        InMemoryReviewRepository(artisans: artisans),
      ),
      nearbyArtisanRepositoryProvider.overrideWithValue(
        InMemoryNearbyArtisanRepository(const [
          NearbyArtisan(
            uid: 'n1',
            firstName: 'يوسف',
            trades: [Trade.plumbing],
            location: GeoLocation(lat: 35.782, lng: -5.79),
            ratingSum: 14,
            ratingCount: 3,
            jobsCount: 12,
            verified: true,
          ),
          NearbyArtisan(
            uid: 'n2',
            firstName: 'كريم',
            trades: [Trade.electricity, Trade.airConditioning],
            location: GeoLocation(lat: 35.77, lng: -5.8),
            jobsCount: 4,
          ),
          NearbyArtisan(
            uid: 'n3',
            firstName: 'حسن',
            trades: [Trade.painting, Trade.plaster],
            location: GeoLocation(lat: 35.765, lng: -5.775),
            ratingSum: 9,
            ratingCount: 2,
            jobsCount: 7,
          ),
        ]),
      ),
      artisanMapBuilderProvider.overrideWithValue(placeholderArtisanMap),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MalemApp()),
  );
  await settle(tester);
  return container;
}

/// Laisse passer les animations (sans attendre les comptes à rebours).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> shot(WidgetTester tester, String name) async {
  await settle(tester);
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('out/$name.png'),
  );
}

void main() {
  setUpAll(loadFonts);

  testWidgets('c_home', (tester) async {
    await pumpDemo(tester, client);
    await shot(tester, 'c_home');
  });

  testWidgets('c_new', (tester) async {
    final c = await pumpDemo(tester, client);
    c.read(routerProvider).push(AppRoutes.newRequest(trade: 'plomberie'));
    await settle(tester);
    await tester.enterText(
      find.byType(TextField).first,
      'تسرب الماء تحت المغسلة، كيسيل بلا توقف',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    FocusManager.instance.primaryFocus?.unfocus();
    await shot(tester, 'c_new');
  });

  testWidgets('c_offers', (tester) async {
    final c = await pumpDemo(tester, client);
    c.read(routerProvider).push(AppRoutes.clientRequest('r-client'));
    await shot(tester, 'c_offers');
  });

  testWidgets('c_map', (tester) async {
    final c = await pumpDemo(tester, client);
    c.read(routerProvider).push(AppRoutes.clientMap);
    await shot(tester, 'c_map');
  });

  testWidgets('a_requests', (tester) async {
    await pumpDemo(tester, artisan);
    await shot(tester, 'a_requests');
  });

  testWidgets('a_offer', (tester) async {
    final c = await pumpDemo(tester, artisan);
    c.read(routerProvider).push(AppRoutes.artisanOffer('r-fuite'));
    await shot(tester, 'a_offer');
  });

  testWidgets('a_mission', (tester) async {
    final c = await pumpDemo(tester, artisan);
    c.read(routerProvider).push(AppRoutes.artisanMission('r-mission'));
    await shot(tester, 'a_mission');
  });
}
