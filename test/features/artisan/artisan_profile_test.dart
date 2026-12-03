import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/reviews/domain/review.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

import '../../menu_helper.dart';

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

ServiceRequest done(String id, DateTime at, int price) => ServiceRequest(
  id: id,
  clientId: 'said',
  trade: Trade.plumbing,
  description: 'Fuite $id',
  address: 'Adresse',
  location: null,
  when: const WhenNow(),
  clientPrice: price,
  status: RequestStatus.done,
  expiresAt: at,
  createdAt: at,
  assignedArtisanId: 'youssef',
  agreedPrice: price,
  doneAt: at,
);

void main() {
  testWidgets(
    'profil et gains : vérifications, gains, présentation, photos, avis',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 7200);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final now = DateTime(2026, 12, 10, 15); // jeudi
      final artisans = InMemoryArtisanRepository();
      final users = InMemoryUserRepository(artisans: artisans);
      await users.createProfile(
        const AppUser(
          uid: 'youssef',
          role: UserRole.artisan,
          name: 'Youssef',
          phone: '+212622222222',
          district: 'Malabata',
        ),
        trades: const [Trade.plumbing],
      );
      artisans.put(
        const ArtisanProfile(
          uid: 'youssef',
          trades: [Trade.plumbing],
          status: ArtisanStatus.approved,
          online: false,
          ratingSum: 9,
          ratingCount: 2,
          jobsCount: 3,
        ),
      );
      final requests = InMemoryRequestRepository(clock: () => now)
        ..addRequest(done('r1', DateTime(2026, 12, 8), 200))
        ..addRequest(done('r2', DateTime(2026, 12, 2), 150))
        ..addRequest(done('r3', DateTime(2026, 11, 20), 400));
      final reviews = InMemoryReviewRepository(artisans: artisans);
      reviews.reviews['r1_said'] = Review(
        requestId: 'r1',
        fromUid: 'said',
        toUid: 'youssef',
        stars: 5,
        comment: 'Travail propre et rapide',
        createdAt: DateTime(2026, 12, 8),
      );
      final storage = InMemoryMediaStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(signedInUid: 'youssef'),
            ),
            userRepositoryProvider.overrideWithValue(users),
            artisanRepositoryProvider.overrideWithValue(artisans),
            requestRepositoryProvider.overrideWithValue(requests),
            offerRepositoryProvider.overrideWithValue(
              InMemoryOfferRepository(),
            ),
            reviewRepositoryProvider.overrideWithValue(reviews),
            locationServiceProvider.overrideWithValue(FakeLocationService()),
            mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
            mediaStorageProvider.overrideWithValue(storage),
            clockProvider.overrideWithValue(() => now),
          ],
          child: const MalemApp(),
        ),
      );
      await settle(tester);
      await openMenuItem(tester, 'open-profile');

      expect(find.text('Profil et gains'), findsWidgets);
      expect(find.text('Youssef'), findsOneWidget);
      // Gains : semaine = r1 (200), mois = r1 + r2 (350).
      expect(
        find.descendant(
          of: find.byKey(const Key('earnings-week')),
          matching: find.text('200 DH'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('earnings-month')),
          matching: find.text('350 DH'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('total-jobs')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(find.text('★ 4,5'), findsOneWidget);
      expect(find.text('Travail propre et rapide'), findsOneWidget);

      // Présentation.
      await tap(tester, find.byKey(const Key('edit-about')));
      await tester.enterText(
        find.byKey(const Key('bio-field')),
        'Plombier depuis 12 ans à Tanger.',
      );
      await tester.enterText(find.byKey(const Key('years-field')), '12');
      await settle(tester);
      await tap(tester, find.byKey(const Key('save-about')));
      expect(
        artisans.artisans['youssef']!.bio,
        'Plombier depuis 12 ans à Tanger.',
      );
      expect(artisans.artisans['youssef']!.yearsExperience, 12);
      expect(find.text('Plombier depuis 12 ans à Tanger.'), findsOneWidget);

      // Réalisations : ajout depuis la galerie, puis suppression.
      await tap(tester, find.byKey(const Key('add-portfolio')));
      await tap(tester, find.byKey(const Key('portfolio-gallery')));
      final photos = artisans.artisans['youssef']!.portfolio;
      expect(photos, hasLength(1));
      expect(photos.single, startsWith('artisans/youssef/portfolio_'));
      expect(storage.uploaded.keys, contains(photos.single));
      await tap(tester, find.byKey(Key('remove-portfolio-${photos.single}')));
      expect(artisans.artisans['youssef']!.portfolio, isEmpty);
    },
  );
}
