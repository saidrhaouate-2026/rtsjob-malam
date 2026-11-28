import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

late FakeAuthRepository auth;
late InMemoryUserRepository users;

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  auth = FakeAuthRepository();
  final artisans = InMemoryArtisanRepository();
  users = InMemoryUserRepository(artisans: artisans);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
      ],
      child: const MalemApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Numéro + code SMS. Le code 123456 est accepté par le faux service.
Future<void> signIn(WidgetTester tester, {String code = '123456'}) async {
  await tester.enterText(find.byKey(const Key('phone-field')), '0600000001');
  await tester.tap(find.byKey(const Key('send-code')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('code-field')), code);
  await tester.pumpAndSettle();
}

Future<void> fillProfile(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('name-field')), 'Sara Bennani');
  await tester.enterText(find.byKey(const Key('district-field')), 'Malabata');
}

Future<void> tapSave(WidgetTester tester) async {
  final button = find.byKey(const Key('save-profile'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('démarre sur l’écran du numéro', (tester) async {
    await pumpApp(tester);
    expect(find.text('Votre numéro de téléphone'), findsOneWidget);
  });

  testWidgets('refuse un numéro invalide', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '0522123456');
    await tester.tap(find.byKey(const Key('send-code')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('numéro de mobile marocain valide'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('code-field')), findsNothing);
  });

  testWidgets('refuse un mauvais code SMS', (tester) async {
    await pumpApp(tester);
    await signIn(tester, code: '000000');
    expect(find.text('Code incorrect. Vérifiez et réessayez.'), findsOneWidget);
    expect(auth.currentUid, isNull);
  });

  testWidgets('inscription client complète → accueil client clair', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    expect(find.text('Comment voulez-vous utiliser Mâlem ?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('role-client')));
    await tester.pumpAndSettle();
    expect(find.text('Votre profil'), findsOneWidget);

    // Formulaire vide → erreurs affichées, rien n'est créé.
    await tapSave(tester);
    expect(find.text('Entrez votre nom (2 à 50 caractères).'), findsOneWidget);
    expect(users.userFor(auth.currentUid!), isNull);

    await fillProfile(tester);
    await tapSave(tester);

    final saved = users.userFor(auth.currentUid!)!;
    expect(saved.role, UserRole.client);
    expect(saved.name, 'Sara Bennani');
    expect(saved.phone, '+212600000001');
    expect(find.text('Bonjour Sara'), findsOneWidget);
    expect(find.text('Plomberie'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Plomberie'))).brightness,
      Brightness.light,
    );
    // Un client n'a pas le bouton « mode artisan ».
    expect(find.byKey(const Key('switch-to-artisan')), findsNothing);
  });

  testWidgets('inscription artisan : métiers obligatoires → mode sombre', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('role-artisan')));
    await tester.pumpAndSettle();
    await fillProfile(tester);

    await tapSave(tester);
    expect(find.text('Choisissez au moins un métier.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trade-plomberie')));
    await tester.tap(find.byKey(const Key('trade-electricite')));
    await tester.pumpAndSettle();
    await tapSave(tester);

    final uid = auth.currentUid!;
    expect(users.userFor(uid)!.role, UserRole.artisan);
    expect(users.artisanTrades[uid], [Trade.plumbing, Trade.electricity]);
    expect(find.text('Hors ligne'), findsOneWidget);
    // Nouvel artisan : en attente de validation par l'admin.
    expect(find.text('Compte en attente de validation'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Hors ligne'))).brightness,
      Brightness.dark,
    );

    // Un artisan peut passer en mode client.
    await tester.tap(find.byKey(const Key('switch-to-client')));
    await tester.pumpAndSettle();
    expect(find.text('De quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('modifier son profil puis se déconnecter', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('role-client')));
    await tester.pumpAndSettle();
    await fillProfile(tester);
    await tapSave(tester);

    await tester.tap(find.byKey(const Key('open-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Mon profil'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('name-field')), 'Sara B.');
    await tapSave(tester);
    expect(users.userFor(auth.currentUid!)!.name, 'Sara B.');

    await tester.tap(find.byKey(const Key('open-profile')));
    await tester.pumpAndSettle();
    final signOut = find.byKey(const Key('sign-out'));
    await tester.ensureVisible(signOut);
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text('Votre numéro de téléphone'), findsOneWidget);
  });

  testWidgets('passage en arabe : sens droite-à-gauche', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('رقم هاتفك'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('رقم هاتفك'))),
      TextDirection.rtl,
    );
  });
}
