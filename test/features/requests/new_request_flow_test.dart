import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/data/location_service.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/invite/presentation/invite.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

import '../../menu_helper.dart';

late InMemoryRequestRepository requests;
late FakeLocationService location;
late FakeMediaCapture capture;
late InMemoryMediaStorage storage;
late DateTime now;

/// Démarre l'application avec un client déjà inscrit (Sara).
Future<void> pumpSignedInClient(
  WidgetTester tester, {
  List<dynamic> extra = const [],
}) async {
  // Écran très haut : tout le formulaire est visible sans défiler.
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  now = DateTime(2026, 12, 1, 10, 0);
  final auth = FakeAuthRepository(signedInUid: 'u-sara');
  final users = InMemoryUserRepository();
  await users.createProfile(
    const AppUser(
      uid: 'u-sara',
      role: UserRole.client,
      name: 'Sara',
      phone: '+212600000001',
      district: 'Malabata',
    ),
  );
  requests = InMemoryRequestRepository(clock: () => now);
  location = FakeLocationService();
  capture = FakeMediaCapture();
  storage = InMemoryMediaStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
        requestRepositoryProvider.overrideWithValue(requests),
        locationServiceProvider.overrideWithValue(location),
        clockProvider.overrideWithValue(() => now),
        mediaCaptureProvider.overrideWithValue(capture),
        mediaStorageProvider.overrideWithValue(storage),
        ...extra,
      ],
      child: const MalemApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(
  WidgetTester tester,
  Finder f, {
  bool settle = true,
}) async {
  await tester.ensureVisible(f);
  settle ? await tester.pumpAndSettle() : await pumpFrames(tester);
  await tester.tap(f);
  settle ? await tester.pumpAndSettle() : await pumpFrames(tester);
}

/// L'écran de suivi contient une animation sans fin (attente des offres) :
/// on avance le temps d'une seconde au lieu d'attendre l'immobilité.
Future<void> pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('toucher « Plomberie » ouvre la demande avec le métier choisi', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    expect(
      find.text('Vous n\'avez pas encore publié de demande.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle demande'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('pick-plomberie')),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('formulaire vide : erreurs affichées, rien n’est envoyé', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('send-request')));
    expect(
      find.text('Décrivez le problème (au moins 10 caractères).'),
      findsOneWidget,
    );
    expect(find.text('Entrez l\'adresse de l\'intervention.'), findsOneWidget);
    expect(requests.requests, isEmpty);
  });

  testWidgets('demande complète avec GPS → écran de suivi → accueil', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Fuite sous l’évier de la cuisine',
    );
    await tapVisible(tester, find.byKey(const Key('use-location')));
    expect(find.text('Avenue Mohammed VI, Malabata, Tanger'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('price-field')), '150');
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );

    expect(requests.requests, hasLength(1));
    final r = requests.requests.values.single;
    expect(r.clientId, 'u-sara');
    expect(r.trade, Trade.plumbing);
    expect(r.clientPrice, 150);
    expect(r.when, isA<WhenNow>());
    expect(r.location, FakeLocationService.malabata);

    // Écran de suivi
    expect(find.text('Votre demande'), findsOneWidget);
    expect(find.text('En attente des offres des artisans…'), findsOneWidget);
    expect(find.text('Offres possibles encore 30:00'), findsOneWidget);
    expect(find.text('Prix proposé : 150 DH'), findsOneWidget);

    // Le temps passe : le compte à rebours diminue puis se termine.
    now = now.add(const Duration(minutes: 4, seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Offres possibles encore 25:30'), findsOneWidget);
    now = now.add(const Duration(minutes: 26));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Délai terminé'), findsOneWidget);

    // Relance : 30 nouvelles minutes (3 fois au plus).
    expect(find.text('Encore 3 relances possibles'), findsOneWidget);
    await tester.tap(find.byKey(const Key('relaunch-request')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(requests.requests.values.single.relaunchCount, 1);
    expect(find.text('Offres possibles encore 30:00'), findsOneWidget);
    now = now.add(const Duration(minutes: 31));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Encore 2 relances possibles'), findsOneWidget);

    // Retour à l'accueil : la dernière demande est affichée.
    await tester.tap(find.byType(BackButton));
    await pumpFrames(tester);
    expect(find.byKey(const Key('last-request')), findsOneWidget);
    expect(find.text('Fuite sous l’évier de la cuisine'), findsOneWidget);
  });

  testWidgets('adresse tapée à la main introuvable → message, pas d’envoi', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    location.knownAddresses = false;
    await tester.tap(find.text('Peinture'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Repeindre un salon de 20 m²',
    );
    await tester.enterText(
      find.byKey(const Key('address-field')),
      'Nulle part',
    );
    await tapVisible(tester, find.byKey(const Key('send-request')));
    expect(
      find.text('Adresse introuvable. Précisez-la ou utilisez votre position.'),
      findsOneWidget,
    );
    expect(requests.requests, isEmpty);
  });

  testWidgets('GPS refusé → message clair', (tester) async {
    await pumpSignedInClient(tester);
    location.failure = LocationFailure.permissionDenied;
    await tester.tap(find.text('Peinture'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('use-location')));
    expect(
      find.textContaining('Autorisez Hand à accéder à votre position'),
      findsOneWidget,
    );
  });

  testWidgets('prix invalide refusé', (tester) async {
    await pumpSignedInClient(tester);
    await tester.tap(find.text('Peinture'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('price-field')), '5');
    await tapVisible(tester, find.byKey(const Key('send-request')));
    expect(find.text('Entrez un prix entre 10 et 100 000 DH.'), findsOneWidget);
  });

  testWidgets('dépannage urgent sans métier → choisir un métier', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tapVisible(tester, find.text('Dépannage urgent'));
    expect(find.text('Dépannage urgent'), findsOneWidget); // titre
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Plus de courant dans tout l’appartement',
    );
    await tester.enterText(
      find.byKey(const Key('address-field')),
      'Rue 1, Malabata',
    );
    await tapVisible(tester, find.byKey(const Key('send-request')));
    expect(find.text('Choisissez au moins un métier.'), findsOneWidget);
    expect(requests.requests, isEmpty);

    await tapVisible(tester, find.byKey(const Key('pick-electricite')));
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );
    expect(requests.requests.values.single.trade, Trade.electricity);
  });

  testWidgets('annuler une demande', (tester) async {
    await pumpSignedInClient(tester);
    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Robinet qui goutte',
    );
    await tester.enterText(
      find.byKey(const Key('address-field')),
      'Rue 1, Malabata',
    );
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );

    await tapVisible(
      tester,
      find.byKey(const Key('cancel-request')),
      settle: false,
    );
    await tester.tap(find.byKey(const Key('confirm-cancel')));
    await pumpFrames(tester);
    expect(requests.requests.values.single.status, RequestStatus.cancelled);
    expect(find.text('Annulée'), findsOneWidget);
    expect(find.byKey(const Key('cancel-request')), findsNothing);

    // Republier : le formulaire est prérempli avec l'ancienne demande.
    await tapVisible(tester, find.byKey(const Key('republish-request')));
    await pumpFrames(tester);
    expect(find.text('Robinet qui goutte'), findsOneWidget);
    expect(find.text('Rue 1, Malabata'), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );
    await pumpFrames(tester);
    expect(requests.requests, hasLength(2));
    final again = requests.requests.values.firstWhere(
      (r) => r.status == RequestStatus.open,
    );
    expect(again.description, 'Robinet qui goutte');
    expect(again.trade, Trade.plumbing);
  });

  testWidgets('photo + message vocal : envoyés avec la demande', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Fuite sous l’évier de la cuisine',
    );
    await tester.enterText(
      find.byKey(const Key('address-field')),
      'Rue 1, Malabata',
    );

    // Deux photos (appareil puis galerie), une supprimée.
    await tapVisible(tester, find.byKey(const Key('add-photo')));
    await tapVisible(tester, find.byKey(const Key('photo-camera')));
    await tapVisible(tester, find.byKey(const Key('add-photo')));
    await tapVisible(tester, find.byKey(const Key('photo-gallery')));
    expect(find.byKey(const Key('draft-photo-1')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('remove-photo-1')));
    expect(find.byKey(const Key('draft-photo-1')), findsNothing);

    // Vocal : enregistrer 3 secondes puis arrêter.
    await tapVisible(
      tester,
      find.byKey(const Key('record-voice')),
      settle: false,
    );
    expect(find.byKey(const Key('recording-bar')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // Pendant l'enregistrement, le chronomètre tourne : pas d'attente « calme ».
    await tester.tap(find.byKey(const Key('stop-recording')));
    await tester.pumpAndSettle();
    // Environ 3 à 4 secondes selon le moment exact de l'appui.
    expect(
      find.textContaining(RegExp(r'Message vocal \(00:0[34]\)')),
      findsOneWidget,
    );

    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );
    final r = requests.requests.values.single;
    expect(r.photos, ['requests/${r.id}/photo_0.jpg']);
    expect(r.voicePath, 'requests/${r.id}/vocal.m4a');
    expect(storage.uploaded.keys, hasLength(2));
  });

  testWidgets('nouveau métier choisi dans « Tous les métiers » : envoyé', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tapVisible(tester, find.byKey(const Key('all-trades')));
    await tapVisible(tester, find.byKey(const Key('sheet-trade-carrelage')));
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Carrelage de la salle de bain à refaire',
    );
    await tapVisible(tester, find.byKey(const Key('use-location')));
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );
    expect(requests.requests, hasLength(1));
    expect(requests.requests.values.single.trade, Trade.tiling);
    expect(find.text('Votre demande'), findsOneWidget);
  });

  testWidgets('recherche : « fuite » → Plomberie, texte repris', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await tester.enterText(
      find.byKey(const Key('search-field')),
      'fuite sous évier',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('search-result-plomberie')));
    await tester.pumpAndSettle();
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text('Plomberie'),
        matching: find.byType(ChoiceChip),
      ),
    );
    expect(chip.selected, isTrue);
    expect(find.text('fuite sous évier'), findsOneWidget);
  });

  testWidgets('« Mes demandes » : vide puis la demande envoyée', (
    tester,
  ) async {
    await pumpSignedInClient(tester);
    await openMenuItem(tester, 'open-history');
    expect(find.byKey(const Key('history-empty')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plomberie'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Fuite sous l’évier de la cuisine',
    );
    await tapVisible(tester, find.byKey(const Key('use-location')));
    await tapVisible(
      tester,
      find.byKey(const Key('send-request')),
      settle: false,
    );
    final id = requests.requests.keys.single;
    await tester.tap(find.byType(BackButton));
    await pumpFrames(tester);
    await tapVisible(
      tester,
      find.byKey(const Key('see-all-requests')),
      settle: false,
    );
    await pumpFrames(tester);
    expect(find.byKey(Key('history-$id')), findsOneWidget);
    await tester.tap(find.byKey(Key('history-$id')));
    await pumpFrames(tester);
    expect(find.text('Votre demande'), findsOneWidget);
  });

  testWidgets('inviter des amis : message prêt avec le lien', (tester) async {
    String? shared;
    await pumpSignedInClient(
      tester,
      extra: [
        inviteSharerProvider.overrideWithValue((text, subject) async {
          shared = text;
        }),
      ],
    );
    await tapVisible(tester, find.byKey(const Key('invite-card')));
    expect(shared, contains('https://malam-a1f50.web.app/telecharger'));
    expect(shared, contains('Hand'));
  });
}
