import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

late FakeAuthRepository auth;
late InMemoryUserRepository users;
late InMemoryArtisanRepository artisans;
late InMemoryMediaStorage storage;

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  auth = FakeAuthRepository();
  artisans = InMemoryArtisanRepository();
  users = InMemoryUserRepository(artisans: artisans);
  storage = InMemoryMediaStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
        mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
        mediaStorageProvider.overrideWithValue(storage),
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
  // Le formulaire est long (16 métiers) : on fait défiler jusqu'au bouton.
  await tester.scrollUntilVisible(
    button,
    300,
    scrollable: find.byType(Scrollable).first,
  );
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

    for (final id in ['plomberie', 'electricite']) {
      final chip = find.byKey(Key('trade-$id'));
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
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
    await tester.scrollUntilVisible(
      signOut,
      300,
      scrollable: find.byType(Scrollable).first,
    );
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

  testWidgets('ville, photo de profil et tous les métiers', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('role-client')));
    await tester.pumpAndSettle();
    await fillProfile(tester);
    // Ville choisie à l'inscription.
    await tester.tap(find.byKey(const Key('city-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rabat').last);
    await tester.pumpAndSettle();
    await tapSave(tester);
    final uid = auth.currentUid!;
    expect(users.userFor(uid)!.city, 'Rabat');

    // Accueil : 6 tuiles + « Tous les métiers ».
    expect(find.text('Carrelage'), findsNothing);
    await tester.tap(find.byKey(const Key('all-trades')));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez un métier'), findsOneWidget);
    final tiling = find.byKey(const Key('sheet-trade-carrelage'));
    await tester.ensureVisible(tiling);
    await tester.pumpAndSettle();
    await tester.tap(tiling);
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle demande'), findsWidgets);
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text('Carrelage'),
        matching: find.byType(ChoiceChip),
      ),
    );
    expect(chip.selected, isTrue);
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();

    // Profil : changer de ville, ajouter puis supprimer la photo.
    await tester.tap(find.byKey(const Key('open-profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-photo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('avatar-gallery')));
    await tester.pumpAndSettle();
    final photo = users.userFor(uid)!.photoUrl;
    expect(photo, startsWith('users/$uid/avatar_'));
    expect(storage.uploaded.keys, contains(photo));
    await tester.tap(find.byKey(const Key('remove-photo')));
    await tester.pumpAndSettle();
    expect(users.userFor(uid)!.photoUrl, isNull);

    await tester.tap(find.byKey(const Key('city-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tanger').last);
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(users.userFor(uid)!.city, 'Tanger');
  });

  testWidgets('un artisan modifie ses métiers depuis son profil', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('role-artisan')));
    await tester.pumpAndSettle();
    await fillProfile(tester);
    final plumbing = find.byKey(const Key('trade-plomberie'));
    await tester.ensureVisible(plumbing);
    await tester.pumpAndSettle();
    await tester.tap(plumbing);
    await tester.pumpAndSettle();
    await tapSave(tester);
    final uid = auth.currentUid!;

    await tester.tap(find.byKey(const Key('open-profile')));
    await tester.pumpAndSettle();
    final editInfo = find.byKey(const Key('edit-my-info'));
    await tester.scrollUntilVisible(
      editInfo,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(editInfo);
    await tester.pumpAndSettle();
    expect(find.text('Mes métiers'), findsOneWidget);
    final moving = find.byKey(const Key('trade-demenagement'));
    await tester.ensureVisible(moving);
    await tester.pumpAndSettle();
    await tester.tap(moving);
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(artisans.artisans[uid]!.trades, [Trade.plumbing, Trade.moving]);
  });

  testWidgets('supprimer son compte : confirmation puis déconnexion', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('role-client')));
    await tester.pumpAndSettle();
    await fillProfile(tester);
    await tapSave(tester);
    final uid = auth.currentUid!;

    await tester.tap(find.byKey(const Key('open-profile')));
    await tester.pumpAndSettle();
    final delete = find.byKey(const Key('delete-account'));
    await tester.scrollUntilVisible(
      delete,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text('Supprimer votre compte ?'), findsOneWidget);
    // Annuler : rien ne se passe.
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(users.deletionRequests, isEmpty);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-account')));
    await tester.pumpAndSettle();
    expect(users.deletionRequests, {uid});
    expect(find.text('Votre numéro de téléphone'), findsOneWidget);
  });
}
