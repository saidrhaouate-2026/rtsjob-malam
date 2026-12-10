import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/core/settings/app_settings.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/feedback/data/feedback_repository.dart';
import 'package:malem/features/feedback/domain/feedback.dart';
import 'package:malem/features/feedback/presentation/feedback_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

import 'menu_helper.dart';

late FakeAuthRepository auth;
late InMemoryUserRepository users;
late InMemoryArtisanRepository artisans;
late InMemoryMediaStorage storage;
late InMemoryFeedbackRepository feedback;

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  auth = FakeAuthRepository();
  artisans = InMemoryArtisanRepository();
  users = InMemoryUserRepository(artisans: artisans);
  storage = InMemoryMediaStorage();
  feedback = InMemoryFeedbackRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
        mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
        mediaStorageProvider.overrideWithValue(storage),
        feedbackRepositoryProvider.overrideWithValue(feedback),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
      ],
      child: const MalemApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Écran d'accueil (A client / B artisan / se connecter), puis numéro et
/// code SMS. Le code 123456 est accepté par le faux service.
Future<void> signIn(
  WidgetTester tester, {
  String code = '123456',
  String start = 'client',
}) async {
  await openPhone(tester, start: start);
  await tester.enterText(find.byKey(const Key('phone-field')), '0600000001');
  await tester.tap(find.byKey(const Key('send-code')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('code-field')), code);
  await tester.pumpAndSettle();
}

/// Depuis l'écran d'accueil : `client`, `artisan` ou `sign-in`.
Future<void> openPhone(WidgetTester tester, {String start = 'client'}) async {
  await tester.tap(find.byKey(Key('welcome-$start')));
  await tester.pumpAndSettle();
}

Future<void> fillProfile(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('first-name-field')), 'Sara');
  await tester.enterText(find.byKey(const Key('last-name-field')), 'Bennani');
  await tester.enterText(find.byKey(const Key('district-field')), 'Malabata');
  // Inscription : mot de passe (et confirmation).
  final password = find.descendant(
    of: find.byKey(const Key('password-field')),
    matching: find.byType(EditableText),
  );
  if (password.evaluate().isNotEmpty) {
    await tester.enterText(password, 'motdepasse1');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('password-confirm-field')),
        matching: find.byType(EditableText),
      ),
      'motdepasse1',
    );
  }
  // Le clavier se ferme (sinon l'écran défile vers le champ actif).
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  // Conditions d'utilisation acceptées (case obligatoire à l'inscription).
  final terms = find.byKey(const Key('terms-checkbox'));
  if (terms.evaluate().isNotEmpty) {
    await tester.ensureVisible(terms);
    await tester.pumpAndSettle();
    await tester.tap(terms);
    await tester.pumpAndSettle();
  }
}

Future<void> typeIn(WidgetTester tester, String key, String value) =>
    tester.enterText(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
      value,
    );

Future<void> scrollToTop(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
  await tester.pumpAndSettle();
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
  testWidgets('démarre sur l’accueil : A client, B artisan, se connecter', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Artisan'), findsOneWidget);
    await openPhone(tester, start: 'artisan');
    // Deux méthodes : adresse e-mail (Google) en premier, puis le numéro.
    expect(find.text('Numéro de téléphone'), findsOneWidget);
    expect(find.text('Adresse e-mail'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Adresse e-mail')).dy,
      lessThan(tester.getTopLeft(find.text('Numéro de téléphone')).dy),
    );
    expect(find.text('Inscription artisan'), findsOneWidget);
  });

  testWidgets('refuse un numéro invalide', (tester) async {
    await pumpApp(tester);
    await openPhone(tester);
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
    // Rôle choisi sur l'accueil : directement le formulaire.
    expect(find.text('Votre profil'), findsOneWidget);

    // Formulaire vide → erreurs affichées, rien n'est créé.
    await tapSave(tester);
    expect(find.text('Entrez 1 à 30 caractères.'), findsNWidgets(2));
    expect(users.userFor(auth.currentUid!), isNull);

    await fillProfile(tester);
    await tapSave(tester);

    final saved = users.userFor(auth.currentUid!)!;
    expect(saved.role, UserRole.client);
    expect(saved.name, 'Sara Bennani');
    expect(saved.firstName, 'Sara');
    expect(saved.lastName, 'Bennani');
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
    await signIn(tester, start: 'artisan');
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
    await openMenuItem(tester, 'switch-to-client');
    await tester.pumpAndSettle();
    expect(find.text('De quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('modifier son profil puis se déconnecter', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);

    await openMenuItem(tester, 'open-profile');
    await tester.pumpAndSettle();
    expect(find.text('Mon profil'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('last-name-field')), 'B.');
    await tapSave(tester);
    expect(users.userFor(auth.currentUid!)!.name, 'Sara B.');

    // Thème « Sombre » puis « Clair ».
    await openMenuItem(tester, 'open-profile');
    await tester.pumpAndSettle();
    final dark = find.text('Sombre');
    await tester.scrollUntilVisible(
      dark,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(dark);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(dark)).brightness, Brightness.dark);
    await tester.tap(find.text('Clair'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(dark)).brightness, Brightness.light);

    final signOut = find.byKey(const Key('sign-out'));
    await tester.scrollUntilVisible(
      signOut,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text('Client'), findsOneWidget);
  });

  testWidgets('passage en arabe : sens droite-à-gauche', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('التسجيل'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('التسجيل'))),
      TextDirection.rtl,
    );
  });

  testWidgets('ville, photo de profil et tous les métiers', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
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
    await openMenuItem(tester, 'open-profile');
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
    await signIn(tester, start: 'artisan');
    await fillProfile(tester);
    final plumbing = find.byKey(const Key('trade-plomberie'));
    await tester.ensureVisible(plumbing);
    await tester.pumpAndSettle();
    await tester.tap(plumbing);
    await tester.pumpAndSettle();
    await tapSave(tester);
    final uid = auth.currentUid!;

    await openMenuItem(tester, 'open-profile');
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
    await fillProfile(tester);
    await tapSave(tester);
    final uid = auth.currentUid!;

    await openMenuItem(tester, 'open-profile');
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
    expect(find.text('Client'), findsOneWidget);
  });

  testWidgets('mot de passe : créé à l’inscription, puis connexion sans SMS', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    // Mots de passe différents → refusé.
    await typeIn(tester, 'password-confirm-field', 'autrechose');
    await tapSave(tester);
    expect(
      find.text('Les deux mots de passe ne sont pas identiques.'),
      findsOneWidget,
    );
    await typeIn(tester, 'password-confirm-field', 'motdepasse1');
    await tapSave(tester);
    expect(auth.passwords['+212600000001'], 'motdepasse1');
    expect(find.text('Bonjour Sara'), findsOneWidget);

    // Déconnexion, puis « Se connecter » : numéro + mot de passe.
    await auth.signOut();
    await tester.pumpAndSettle();
    await openPhone(tester, start: 'sign-in');
    expect(find.byKey(const Key('login-password-field')), findsOneWidget);
    await typeIn(tester, 'login-phone-field', '0600000001');
    await typeIn(tester, 'login-password-field', 'mauvais123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Numéro ou mot de passe incorrect.'), findsOneWidget);
    await typeIn(tester, 'login-password-field', 'motdepasse1');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Sara'), findsOneWidget);
  });

  testWidgets('mot de passe oublié : SMS puis nouveau mot de passe', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);
    await auth.signOut();
    await tester.pumpAndSettle();

    await openPhone(tester, start: 'sign-in');
    await tester.tap(find.byKey(const Key('forgot-password')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reset-hint')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phone-field')), '0600000001');
    await tester.tap(find.byKey(const Key('send-code')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('code-field')), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Nouveau mot de passe'), findsOneWidget);
    await typeIn(tester, 'new-password-field', 'nouveau2026');
    await typeIn(tester, 'confirm-password-field', 'nouveau2026');
    await tester.tap(find.byKey(const Key('save-password')));
    await tester.pumpAndSettle();
    expect(auth.passwords['+212600000001'], 'nouveau2026');
    expect(find.text('Bonjour Sara'), findsOneWidget);
  });

  testWidgets('ancien compte sans mot de passe : on le crée d’abord', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);
    // Simule un compte créé avant les mots de passe.
    auth.passwords.clear();
    await auth.signOut();
    await tester.pumpAndSettle();
    await signIn(tester);
    expect(find.text('Créez votre mot de passe'), findsOneWidget);
    await typeIn(tester, 'new-password-field', 'court');
    await tester.tap(find.byKey(const Key('save-password')));
    await tester.pumpAndSettle();
    expect(find.text('Au moins 8 caractères.'), findsWidgets);
    await typeIn(tester, 'new-password-field', 'motdepasse1');
    await typeIn(tester, 'confirm-password-field', 'motdepasse1');
    await tester.tap(find.byKey(const Key('save-password')));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Sara'), findsOneWidget);
  });

  testWidgets(
    'inscription : conditions obligatoires ; ancien compte : à accepter',
    (tester) async {
      await pumpApp(tester);
      await signIn(tester);
      await fillProfile(tester);
      // Décocher la case : l'inscription est refusée.
      final terms = find.byKey(const Key('terms-checkbox'));
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      await tester.pumpAndSettle();
      await tapSave(tester);
      expect(
        find.text('Vous devez accepter les conditions pour continuer.'),
        findsOneWidget,
      );
      final uid = auth.currentUid!;
      expect(users.userFor(uid), isNull);
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      await tester.pumpAndSettle();
      await tapSave(tester);
      expect(users.userFor(uid)!.termsVersion, Terms.version);

      // Ancien compte (conditions jamais acceptées) : écran d'acceptation.
      final old = users.userFor(uid)!;
      await users.updateProfile(
        AppUser(
          uid: old.uid,
          role: old.role,
          name: old.name,
          phone: old.phone,
          firstName: old.firstName,
          lastName: old.lastName,
          district: old.district,
          termsVersion: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('accept-terms')), findsOneWidget);
      await tester.tap(find.byKey(const Key('accept-terms')));
      await tester.pumpAndSettle();
      expect(
        find.text('Vous devez accepter les conditions pour continuer.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('terms-checkbox')));
      await tester.tap(find.byKey(const Key('accept-terms')));
      await tester.pumpAndSettle();
      expect(find.text('Bonjour Sara'), findsOneWidget);
    },
  );

  testWidgets('compte client qui touche « Artisan » : reste client', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);
    await auth.signOut();
    await tester.pumpAndSettle();
    await signIn(tester, start: 'artisan');
    expect(find.text('Bonjour Sara'), findsOneWidget);
    expect(find.byKey(const Key('client-only-notice')), findsOneWidget);
    expect(find.byKey(const Key('switch-to-artisan')), findsNothing);
  });

  testWidgets('menu ☰ : profil en haut, options, déconnexion', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);

    await tester.tap(find.byKey(const Key('open-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-drawer')), findsOneWidget);
    expect(find.text('Sara Bennani'), findsWidgets);
    expect(find.text('Mode client'), findsOneWidget);
    expect(find.byKey(const Key('open-history')), findsOneWidget);
    expect(find.byKey(const Key('menu-map')), findsOneWidget);
    // Étoiles sous le numéro (pas encore d'avis).
    expect(find.text("Pas encore d'avis"), findsOneWidget);
    // Ordre : mon profil en premier.
    expect(
      tester.getTopLeft(find.byKey(const Key('open-profile'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('open-history'))).dy),
    );
    // Compte client : pas de passage en mode artisan.
    expect(find.byKey(const Key('switch-to-artisan')), findsNothing);

    await tester.tap(find.byKey(const Key('open-history')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Mes demandes'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await openMenuItem(tester, 'menu-sign-out');
    await tester.pumpAndSettle();
    expect(find.text('Client'), findsOneWidget); // écran d'accueil
  });

  testWidgets('Continuer avec Google : numéro saisi, pas de mot de passe', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPhone(tester, start: 'artisan');
    await tester.ensureVisible(find.byKey(const Key('google-sign-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('google-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Votre profil'), findsOneWidget);
    // Pas de mot de passe Hand, mais un numéro à saisir.
    expect(find.byKey(const Key('password-field')), findsNothing);
    expect(find.byKey(const Key('profile-phone-field')), findsOneWidget);

    await fillProfile(tester);
    await tester.ensureVisible(find.byKey(const Key('trade-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trade-plomberie')));
    await tester.pumpAndSettle();
    // Numéro manquant : refusé.
    await tapSave(tester);
    expect(users.userFor('uid-google'), isNull);

    final phone = find.byKey(const Key('profile-phone-field'));
    await tester.ensureVisible(phone);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: phone, matching: find.byType(EditableText)),
      '07 12 34 56 78',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapSave(tester);

    final saved = users.userFor('uid-google')!;
    expect(saved.role, UserRole.artisan);
    expect(saved.phone, '+212712345678');
    expect(saved.termsVersion, Terms.version);
  });

  testWidgets('Continuer avec Google aussi depuis « Se connecter »', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPhone(tester, start: 'sign-in');
    auth.googleCancels = true;
    await tester.tap(find.byKey(const Key('google-sign-in')));
    await tester.pumpAndSettle();
    // Fenêtre Google fermée : aucun message d'erreur, on reste ici.
    expect(find.byKey(const Key('google-error')), findsNothing);
    expect(auth.currentUid, isNull);

    auth.googleCancels = false;
    await tester.tap(find.byKey(const Key('google-sign-in')));
    await tester.pumpAndSettle();
    // Nouveau compte sans rôle : choix client / artisan.
    expect(auth.currentUid, 'uid-google');
    expect(find.byKey(const Key('google-sign-in')), findsNothing);
  });

  testWidgets('supprimer son compte depuis le menu ☰', (tester) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);
    await openMenuItem(tester, 'menu-delete-account');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-account')));
    await tester.pumpAndSettle();
    expect(auth.currentUid, isNull);
    expect(find.text('Client'), findsOneWidget); // écran d'accueil
  });

  testWidgets('Signaler un problème depuis le menu, avec une capture', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await fillProfile(tester);
    await tapSave(tester);
    await openMenuItem(tester, 'menu-feedback');
    await tester.pumpAndSettle();
    expect(find.text('Signaler un problème'), findsOneWidget);

    // Message trop court : refusé.
    await tester.enterText(find.byKey(const Key('feedback-message')), 'bug');
    await tester.tap(find.byKey(const Key('feedback-send')));
    await tester.pumpAndSettle();
    expect(find.textContaining('10 caractères minimum'), findsOneWidget);
    expect(feedback.items, isEmpty);

    await tester.tap(find.byKey(const Key('feedback-kind-idea')));
    await tester.enterText(
      find.byKey(const Key('feedback-message')),
      'Ajouter un bouton pour partager la demande',
    );
    await tester.tap(find.byKey(const Key('feedback-photo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feedback-photo-added')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('feedback-send')));
    await tester.tap(find.byKey(const Key('feedback-send')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(feedback.items, hasLength(1));
    final f = feedback.items.single;
    expect(f.kind, FeedbackKind.idea);
    expect(f.fromUid, auth.currentUid);
    expect(f.role, 'client');
    expect(f.appVersion, '1.0.0 (1)');
    expect(f.photo, startsWith('feedback/${auth.currentUid}/'));
    expect(storage.uploaded.keys, contains(f.photo));
    expect(find.textContaining('Merci !'), findsOneWidget);
    expect(find.byKey(const Key('feedback-message')), findsNothing);
  });

  testWidgets('premier lancement : présentation en 3 pages, puis l’accueil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final store = MemorySettingsStore();
    Widget app() => ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        settingsStoreProvider.overrideWithValue(store),
        introEnabledProvider.overrideWithValue(true),
      ],
      child: const MalemApp(),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Publiez votre besoin'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro-next')));
    await tester.pumpAndSettle();
    expect(find.text('Recevez des offres'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro-next')));
    await tester.pumpAndSettle();
    expect(find.text('Commencer'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome-client')), findsOneWidget);
    expect(store.read('introSeen'), '1');

    // Lancement suivant : directement l'accueil.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('intro-pages')), findsNothing);
    expect(find.byKey(const Key('welcome-client')), findsOneWidget);
  });

  testWidgets('présentation : « Passer » mène à l’accueil', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          introEnabledProvider.overrideWithValue(true),
        ],
        child: const MalemApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intro-skip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome-client')), findsOneWidget);
  });
}
