import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/map/presentation/artisans_map_screen.dart';
import 'package:malem/features/map/data/nearby_repository.dart';
import 'package:malem/features/map/domain/nearby_artisan.dart';
import 'package:malem/features/map/presentation/map_placeholder.dart';
import 'package:malem/features/map/presentation/map_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/geohash.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

const youssef = NearbyArtisan(
  uid: 'y',
  firstName: 'Youssef',
  trades: [Trade.plumbing],
  location: GeoLocation(lat: 35.782, lng: -5.79), // ≈ 0,5 km
  ratingSum: 9,
  ratingCount: 2,
  jobsCount: 5,
  verified: true,
);
const karim = NearbyArtisan(
  uid: 'k',
  firstName: 'Karim',
  trades: [Trade.electricity],
  location: GeoLocation(lat: 35.80, lng: -5.80), // ≈ 2,6 km
);
const loin = NearbyArtisan(
  uid: 'l',
  firstName: 'Loin',
  trades: [Trade.plumbing],
  location: GeoLocation(lat: 35.57, lng: -5.37), // Tétouan, > 10 km
);

void main() {
  test('recherche : 10 km max, du plus proche au plus loin, par métier', () {
    const here = GeoLocation(lat: 35.7807, lng: -5.7870);
    final all = NearbySearch.around(here, [karim, loin, youssef]);
    expect([for (final e in all) e.$1.uid], ['y', 'k']);
    final plumbers = NearbySearch.around(here, [
      karim,
      loin,
      youssef,
    ], trade: Trade.plumbing);
    expect([for (final e in plumbers) e.$1.uid], ['y']);
    expect(
      NearbySearch.cellsAround(here),
      contains(Geohash.encode(here.lat, here.lng, precision: 4)),
    );
  });

  testWidgets('carte : liste des artisans proches, filtre, demander', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final users = InMemoryUserRepository();
    await users.createProfile(
      const AppUser(
        uid: 'sara',
        role: UserRole.client,
        name: 'Sara Bennani',
        phone: '+212600000001',
        district: 'Malabata',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(signedInUid: 'sara'),
          ),
          userRepositoryProvider.overrideWithValue(users),
          artisanRepositoryProvider.overrideWithValue(
            InMemoryArtisanRepository(),
          ),
          offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
          requestRepositoryProvider.overrideWithValue(
            InMemoryRequestRepository(),
          ),
          locationServiceProvider.overrideWithValue(FakeLocationService()),
          nearbyArtisanRepositoryProvider.overrideWithValue(
            InMemoryNearbyArtisanRepository([karim, loin, youssef]),
          ),
          artisanMapBuilderProvider.overrideWithValue(placeholderArtisanMap),
        ],
        child: const MalemApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('open-map')));
    await tester.tap(find.byKey(const Key('open-map')));
    await tester.pumpAndSettle();

    expect(find.text('Artisans autour de moi'), findsOneWidget);
    expect(find.byKey(const Key('map-placeholder')), findsOneWidget);
    expect(find.byKey(const Key('map-artisan-y')), findsOneWidget);
    expect(find.byKey(const Key('map-artisan-k')), findsOneWidget);
    expect(find.byKey(const Key('map-artisan-l')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('map-filter-electricite')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('map-filter-electricite')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-artisan-y')), findsNothing);
    expect(find.byKey(const Key('map-artisan-k')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('map-request-k')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('map-request-k')));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle demande'), findsWidgets);
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text('Électricité'),
        matching: find.byType(ChoiceChip),
      ),
    );
    expect(chip.selected, isTrue);
  });

  test('métiers sur la carte : 3 au plus, puis « +N »', () {
    expect(tradesSummary(['Plomberie']), 'Plomberie');
    expect(
      tradesSummary(['Plomberie', 'Électricité', 'Peinture']),
      'Plomberie · Électricité · Peinture',
    );
    expect(tradesSummary(List.generate(16, (i) => 'M$i')), 'M0 · M1 · M2 +13');
  });
}
