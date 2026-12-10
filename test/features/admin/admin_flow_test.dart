import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/admin/presentation/admin_providers.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

import '../../menu_helper.dart';

late InMemoryArtisanRepository artisans;

Future<void> pumpAs(WidgetTester tester, String uid) async {
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  artisans = InMemoryArtisanRepository();
  final users = InMemoryUserRepository(artisans: artisans);
  await users.createProfile(
    const AppUser(
      uid: 'boss',
      role: UserRole.client,
      name: 'Said',
      phone: '+212600000001',
      district: 'Malabata',
    ),
  );
  await users.createProfile(
    const AppUser(
      uid: 'haitam',
      role: UserRole.artisan,
      name: 'Haitam',
      phone: '+212600000002',
      district: 'Beni Makada',
    ),
    trades: const [Trade.plumbing],
  );
  final requests = InMemoryRequestRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(signedInUid: uid),
        ),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        requestRepositoryProvider.overrideWithValue(requests),
        adminRepositoryProvider.overrideWithValue(
          InMemoryAdminRepository(
            users: users,
            artisans: artisans,
            requests: requests,
            admins: {'boss'},
          ),
        ),
      ],
      child: const MalemApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('admin : valider un artisan après vérification de la CIN', (
    tester,
  ) async {
    await pumpAs(tester, 'boss');
    await openMenuItem(tester, 'open-profile');
    await tap(tester, find.byKey(const Key('open-admin')));
    expect(find.text('Administration'), findsOneWidget);
    // Premier onglet : les chiffres clés (2 inscrits, 1 artisan en attente).
    expect(find.byKey(const Key('admin-stats')), findsOneWidget);
    expect(find.text('Inscrits'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('admin-stats')),
        matching: find.text('2'),
      ),
      findsWidgets,
    );
    await tap(tester, find.byKey(const Key('tab-artisans')));
    expect(find.byKey(const Key('admin-artisan-haitam')), findsOneWidget);
    expect(find.text('Haitam'), findsOneWidget);
    expect(find.text('+212 6 00 00 00 02'), findsOneWidget);

    // Sans CIN vérifiée : refus.
    await tap(tester, find.byKey(const Key('approve-haitam')));
    expect(
      find.text('Vérifiez d\'abord la CIN de l\'artisan.'),
      findsOneWidget,
    );
    expect(artisans.artisans['haitam']!.status, ArtisanStatus.pending);

    await tap(tester, find.byKey(const Key('cin-haitam')));
    expect(artisans.artisans['haitam']!.verifiedCin, isTrue);
    await tap(tester, find.byKey(const Key('approve-haitam')));
    expect(artisans.artisans['haitam']!.status, ArtisanStatus.approved);
    // Il quitte la liste « En attente ».
    expect(find.byKey(const Key('admin-artisan-haitam')), findsNothing);

    // Puis suspension depuis « Validés ».
    await tap(tester, find.byKey(const Key('filter-approved')));
    await tap(tester, find.byKey(const Key('suspend-haitam')));
    await tap(tester, find.byKey(const Key('confirm-suspend')));
    expect(artisans.artisans['haitam']!.status, ArtisanStatus.suspended);
  });

  testWidgets('non-admin : pas de bouton « Mode admin »', (tester) async {
    await pumpAs(tester, 'haitam');
    await openMenuItem(tester, 'open-profile');
    expect(find.byKey(const Key('open-admin')), findsNothing);
  });
}
