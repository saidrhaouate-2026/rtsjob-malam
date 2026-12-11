import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/domain/artisan_profile.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/chat/data/chat_repository.dart';
import 'package:malem/features/chat/presentation/chat_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/offers/domain/offer.dart';
import 'package:malem/features/profile/domain/app_user.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/requests/presentation/request_providers.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:material_ui/material_ui.dart';

import '../../menu_helper.dart';

late InMemoryArtisanRepository artisans;
late InMemoryRequestRepository requests;
late InMemoryOfferRepository offers;
late InMemoryChatRepository chats;
late InMemoryMediaStorage storage;
late DateTime now;

ServiceRequest demand(
  String id, {
  required GeoLocation at,
  Trade trade = Trade.plumbing,
  int? price = 200,
}) => ServiceRequest(
  id: id,
  clientId: 'client',
  trade: trade,
  description: 'Demande $id à traiter',
  address: 'Adresse $id',
  location: at,
  when: const WhenNow(),
  clientPrice: price,
  status: RequestStatus.open,
  createdAt: now,
  expiresAt: now.add(ServiceRequest.openDuration),
);

/// Youssef, plombier à Malabata.
Future<void> pumpArtisan(
  WidgetTester tester, {
  ArtisanStatus status = ArtisanStatus.approved,
}) async {
  tester.view.physicalSize = const Size(1080, 7200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  now = DateTime(2026, 12, 1, 10);
  artisans = InMemoryArtisanRepository()
    ..put(
      ArtisanProfile(
        uid: 'youssef',
        trades: const [Trade.plumbing],
        status: status,
        online: false,
      ),
    );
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
  // createProfile a recréé la fiche en « pending » : on remet le statut voulu.
  artisans.put(
    ArtisanProfile(
      uid: 'youssef',
      trades: const [Trade.plumbing],
      status: status,
      online: false,
    ),
  );
  requests = InMemoryRequestRepository(clock: () => now)
    // ~300 m : visible
    ..addRequest(
      demand('proche', at: const GeoLocation(lat: 35.7807, lng: -5.7870)),
    )
    // ~8,9 km : visible seulement après 5 min
    ..addRequest(
      demand('loin', at: const GeoLocation(lat: 35.8580, lng: -5.7870)),
    )
    // autre métier : jamais visible
    ..addRequest(
      demand(
        'peinture',
        at: const GeoLocation(lat: 35.7790, lng: -5.7870),
        trade: Trade.painting,
      ),
    );
  offers = InMemoryOfferRepository();
  requests.offers = offers;
  chats = InMemoryChatRepository(clock: () => now);
  storage = InMemoryMediaStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(signedInUid: 'youssef'),
        ),
        userRepositoryProvider.overrideWithValue(users),
        artisanRepositoryProvider.overrideWithValue(artisans),
        requestRepositoryProvider.overrideWithValue(requests),
        offerRepositoryProvider.overrideWithValue(offers),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        clockProvider.overrideWithValue(() => now),
        chatRepositoryProvider.overrideWithValue(chats),
        mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
        mediaStorageProvider.overrideWithValue(storage),
      ],
      child: const MalemApp(),
    ),
  );
  await settle(tester);
}

/// L'écran se met à jour chaque seconde (comptes à rebours) : on avance le
/// temps au lieu d'attendre qu'il soit immobile.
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
  testWidgets('poser une question au client : texte, photo, vocal, réponse', (
    tester,
  ) async {
    await pumpArtisan(tester);
    await tap(tester, find.byKey(const Key('online-switch')));
    expect(find.text('Poser une question au client'), findsWidgets);
    await tap(tester, find.byKey(const Key('ask-proche')));
    expect(find.byKey(const Key('chat-empty')), findsOneWidget);

    // Texte.
    await tester.enterText(
      find.byKey(const Key('chat-input')),
      'Le robinet est sous l’évier ?',
    );
    await settle(tester);
    await tap(tester, find.byKey(const Key('chat-send')));
    final key = InMemoryChatRepository.key('proche', 'youssef');
    expect(chats.messages[key]!.single.text, 'Le robinet est sous l’évier ?');
    expect(chats.threads[key]!.clientId, 'client');
    expect(chats.threads[key]!.artisanName, 'Youssef');
    expect(find.text('Le robinet est sous l’évier ?'), findsOneWidget);

    // Photo (appareil photo).
    await tap(tester, find.byKey(const Key('chat-photo')));
    await tap(tester, find.byKey(const Key('chat-photo-camera')));
    final photo = chats.messages[key]!.last.photo!;
    expect(photo, startsWith('chats/proche/youssef/photo_'));
    expect(storage.uploaded, contains(photo));

    // Message vocal.
    await tap(tester, find.byKey(const Key('chat-voice')));
    await tester.pump(const Duration(seconds: 3));
    await tap(tester, find.byKey(const Key('chat-voice-send')));
    final voice = chats.messages[key]!.last;
    expect(voice.voice, startsWith('chats/proche/youssef/vocal_'));
    expect(voice.voiceSeconds, greaterThanOrEqualTo(1));
    expect(chats.messages[key], hasLength(3));

    // Le client répond : « Nouveau message » sur la carte.
    await chats.send(
      chats.threads[key]!,
      from: 'client',
      text: 'Oui, sous l’évier.',
    );
    await settle(tester);
    expect(find.text('Oui, sous l’évier.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Nouveau message'), findsOneWidget);
  });

  testWidgets('offre refusée par le client : message clair, plus d’envoi', (
    tester,
  ) async {
    await pumpArtisan(tester);
    // Voyant rouge hors ligne, vert une fois disponible.
    expect(find.byKey(const Key('my-status-off')), findsOneWidget);
    await tap(tester, find.byKey(const Key('online-switch')));
    expect(find.byKey(const Key('my-status-on')), findsOneWidget);
    await tap(tester, find.byKey(const Key('accept-price-proche')));
    await tap(tester, find.byKey(const Key('send-offer')));
    await offers.decline('proche', 'youssef');
    await settle(tester);

    expect(find.byKey(const Key('offer-closed-proche')), findsOneWidget);
    expect(find.text('Votre offre déjà refusée'), findsOneWidget);
    expect(find.byKey(const Key('accept-price-proche')), findsNothing);
    expect(find.byKey(const Key('propose-proche')), findsNothing);
  });

  testWidgets('le client propose un prix : accepter, puis garder le sien', (
    tester,
  ) async {
    await pumpArtisan(tester);
    await tap(tester, find.byKey(const Key('online-switch')));
    await tap(tester, find.byKey(const Key('accept-price-proche')));
    await tap(tester, find.byKey(const Key('send-offer')));
    Offer mine() =>
        offers.offers[InMemoryOfferRepository.key('proche', 'youssef')]!;
    expect(mine().price, 200);

    // Le client propose 170 DH : bandeau sur la carte de la demande.
    await offers.proposeCounter(mine(), 170);
    await settle(tester);
    expect(find.text('Le client propose 170 DH'), findsOneWidget);
    // En haut de l'écran principal, dans sa propre rubrique.
    expect(find.byKey(const Key('counter-section')), findsOneWidget);
    expect(find.text('Un client propose un autre prix'), findsOneWidget);
    await tap(tester, find.byKey(const Key('accept-counter-proche')));
    expect(mine().price, 170);
    expect(mine().counterStatus, CounterStatus.accepted);
    expect(find.byKey(const Key('counter-banner-proche')), findsNothing);
    expect(find.byKey(const Key('counter-section')), findsNothing);
    expect(find.text('Votre offre : 170 DH · 30 min'), findsOneWidget);

    // Nouvelle proposition à 150 DH : l'artisan garde son prix.
    await offers.proposeCounter(mine(), 150);
    await settle(tester);
    await tap(tester, find.byKey(const Key('keep-price-proche')));
    expect(mine().price, 170);
    expect(mine().counterStatus, CounterStatus.declined);
    expect(mine().counterCount, 2);
  });

  testWidgets('artisan en attente : message, interrupteur bloqué', (
    tester,
  ) async {
    await pumpArtisan(tester, status: ArtisanStatus.pending);
    expect(find.text('Compte en attente de validation'), findsOneWidget);
    final sw = tester.widget<SwitchListTile>(
      find.byKey(const Key('online-switch')),
    );
    expect(sw.onChanged, isNull);
  });

  testWidgets('hors ligne : aucune demande ; disponible : la plus proche', (
    tester,
  ) async {
    await pumpArtisan(tester);
    expect(find.byKey(const Key('request-proche')), findsNothing);

    await tap(tester, find.byKey(const Key('online-switch')));
    expect(artisans.artisans['youssef']!.online, isTrue);
    expect(
      artisans.artisans['youssef']!.location,
      FakeLocationService.malabata,
    );
    expect(find.byKey(const Key('request-proche')), findsOneWidget);
    expect(find.byKey(const Key('request-loin')), findsNothing);
    expect(find.byKey(const Key('request-peinture')), findsNothing);
    expect(find.text('Accepter 200 DH'), findsOneWidget);

    // Sa propre demande (publiée en mode client) n'apparaît pas.
    requests.addRequest(
      ServiceRequest(
        id: 'mienne',
        clientId: 'youssef',
        trade: Trade.plumbing,
        description: 'Ma propre demande',
        address: 'Chez moi',
        location: FakeLocationService.malabata,
        when: const WhenNow(),
        clientPrice: 100,
        status: RequestStatus.open,
        createdAt: now,
        expiresAt: now.add(ServiceRequest.openDuration),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('request-mienne')), findsNothing);

    // 5 minutes sans réponse : le rayon passe à 10 km.
    now = now.add(const Duration(minutes: 5));
    await settle(tester);
    expect(find.byKey(const Key('request-loin')), findsOneWidget);

    // 30 minutes : plus rien.
    now = now.add(const Duration(minutes: 25));
    await settle(tester);
    expect(find.byKey(const Key('request-proche')), findsNothing);
  });

  testWidgets('proposer son prix : +/−, délai, message, envoi, retrait', (
    tester,
  ) async {
    await pumpArtisan(tester);
    await tap(tester, find.byKey(const Key('online-switch')));
    await tap(tester, find.byKey(const Key('accept-price-proche')));

    expect(find.text('Proposer mon prix'), findsWidgets);
    expect(find.text('200 DH'), findsWidgets);
    await tap(tester, find.byKey(const Key('price-plus')));
    await tap(tester, find.byKey(const Key('price-plus')));
    expect(
      tester.widget<Text>(find.byKey(const Key('price-value'))).data,
      '220 DH',
    );
    await tap(tester, find.byKey(const Key('price-minus')));
    await tap(tester, find.byKey(const Key('eta-15')));
    await tester.enterText(
      find.byKey(const Key('offer-message')),
      'J’ai les pièces',
    );
    await tap(tester, find.byKey(const Key('send-offer')));

    final saved =
        offers.offers[InMemoryOfferRepository.key('proche', 'youssef')]!;
    expect(saved.price, 210);
    expect(saved.etaMinutes, 15);
    expect(saved.message, 'J’ai les pièces');
    expect(saved.artisanName, 'Youssef');
    expect(saved.status, OfferStatus.pending);

    // De retour sur la liste : l'offre est affichée.
    expect(find.text('Votre offre : 210 DH · 15 min'), findsOneWidget);

    // Modifier : l'écran reprend l'offre envoyée, puis on la retire.
    await tap(tester, find.text('Modifier mon offre'));
    expect(
      tester.widget<Text>(find.byKey(const Key('price-value'))).data,
      '210 DH',
    );
    expect(find.text('Mettre à jour l\'offre'), findsOneWidget);
    await tap(tester, find.byKey(const Key('withdraw-offer')));
    expect(
      offers.offers[InMemoryOfferRepository.key('proche', 'youssef')]!.status,
      OfferStatus.withdrawn,
    );
    expect(find.text('Offre retirée'), findsWidgets);
  });

  testWidgets('prix saisi au clavier : 1 000 DH, montant invalide refusé', (
    tester,
  ) async {
    await pumpArtisan(tester);
    await tap(tester, find.byKey(const Key('online-switch')));
    await tap(tester, find.byKey(const Key('accept-price-proche')));

    await tap(tester, find.byKey(const Key('price-edit')));
    await tester.enterText(find.byKey(const Key('price-input')), '5');
    await tap(tester, find.byKey(const Key('price-input-ok')));
    expect(find.text('Entrez un prix entre 10 et 100 000 DH.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('price-input')), '1200');
    await tap(tester, find.byKey(const Key('price-input-ok')));
    expect(
      tester.widget<Text>(find.byKey(const Key('price-value'))).data,
      '1200 DH',
    );
    await tap(tester, find.byKey(const Key('send-offer')));
    expect(
      offers.offers[InMemoryOfferRepository.key('proche', 'youssef')]!.price,
      1200,
    );
  });

  testWidgets('sans prix client : départ à 150 DH et raccourcis', (
    tester,
  ) async {
    await pumpArtisan(tester);
    requests.addRequest(
      demand(
        'sansprix',
        at: const GeoLocation(lat: 35.7785, lng: -5.7870),
        price: null,
      ),
    );
    await tap(tester, find.byKey(const Key('online-switch')));
    expect(
      find.text('Pas de prix proposé : faites votre offre'),
      findsOneWidget,
    );
    await tap(tester, find.byKey(const Key('propose-sansprix')));
    expect(
      tester.widget<Text>(find.byKey(const Key('price-value'))).data,
      '150 DH',
    );
    await tap(tester, find.byKey(const Key('shortcut-250')));
    expect(
      tester.widget<Text>(find.byKey(const Key('price-value'))).data,
      '250 DH',
    );
  });

  testWidgets('offre acceptée par le client : mission affichée', (
    tester,
  ) async {
    await pumpArtisan(tester);
    await tap(tester, find.byKey(const Key('online-switch')));
    await tap(tester, find.byKey(const Key('accept-price-proche')));
    await tap(tester, find.byKey(const Key('send-offer')));
    final offer =
        offers.offers[InMemoryOfferRepository.key('proche', 'youssef')]!;
    await requests.acceptOffer(
      requests.requests['proche']!,
      offer,
      clientPhone: '+212600000001',
    );
    await settle(tester);
    expect(find.byKey(const Key('mission-proche')), findsOneWidget);
    expect(find.text('Offre acceptée par le client'), findsOneWidget);
    expect(find.text('Prix convenu : 200 DH'), findsOneWidget);
    // La demande n'est plus dans la liste des demandes ouvertes.
    expect(find.byKey(const Key('request-proche')), findsNothing);

    // « Mes interventions » : la mission y figure.
    await openMenuItem(tester, 'open-history');
    expect(find.text('Mes interventions'), findsOneWidget);
    expect(find.byKey(const Key('history-proche')), findsOneWidget);
  });
}
