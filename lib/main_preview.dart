import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/map/data/nearby_repository.dart';
import 'features/map/domain/nearby_artisan.dart';
import 'features/map/presentation/map_placeholder.dart';
import 'features/map/presentation/map_providers.dart';

import 'app.dart';
import 'core/dev/fake_repositories.dart';
import 'features/admin/presentation/admin_providers.dart';
import 'features/artisan/domain/artisan_profile.dart';
import 'features/artisan/presentation/artisan_providers.dart';
import 'features/profile/domain/app_user.dart';
import 'features/auth/presentation/auth_providers.dart';
import 'features/media/presentation/media_providers.dart';
import 'features/offers/domain/offer.dart';
import 'features/profile/presentation/profile_providers.dart';
import 'features/requests/domain/service_request.dart';
import 'features/requests/presentation/request_providers.dart';
import 'features/trades/domain/trade.dart';

/// Version de démonstration SANS Firebase (code SMS : 123456).
/// Les artisans sont validés d'office et deux demandes d'exemple attendent
/// à Tanger. Lancement : flutter run -t lib/main_preview.dart
void main() {
  final artisans = InMemoryArtisanRepository();
  final requests = InMemoryRequestRepository();
  final offers = InMemoryOfferRepository();
  requests
    ..offers = offers
    ..artisans = artisans;
  final now = DateTime.now();
  requests
    ..addRequest(
      ServiceRequest(
        id: 'demo-1',
        clientId: 'client-demo',
        trade: Trade.plumbing,
        description:
            'Fuite sous l\'évier de la cuisine, l\'eau coule sans arrêt.',
        address: 'Rue Al Amal, Malabata',
        location: const GeoLocation(lat: 35.7795, lng: -5.7850),
        when: const WhenNow(),
        clientPrice: 200,
        status: RequestStatus.open,
        createdAt: now,
        expiresAt: now.add(ServiceRequest.openDuration),
      ),
    )
    ..addRequest(
      ServiceRequest(
        id: 'demo-2',
        clientId: 'client-demo',
        trade: Trade.electricity,
        description: 'Plus de courant dans le salon depuis ce matin.',
        address: 'Boulevard de Paris, Centre-ville',
        location: const GeoLocation(lat: 35.7700, lng: -5.8100),
        when: const WhenToday(),
        clientPrice: null,
        status: RequestStatus.open,
        createdAt: now,
        expiresAt: now.add(ServiceRequest.openDuration),
      ),
    );

  // Le compte client de démo (06 00 00 00 01) a déjà une demande avec deux offres.
  const demoClient = 'uid-+212600000001';
  requests.addRequest(
    ServiceRequest(
      id: 'demo-client',
      clientId: demoClient,
      trade: Trade.plumbing,
      description: 'Fuite d\'eau dans la cuisine',
      address: 'Route de Rabat, Tanger',
      location: const GeoLocation(lat: 35.7780, lng: -5.7870),
      when: const WhenNow(),
      clientPrice: 250,
      status: RequestStatus.open,
      createdAt: now,
      expiresAt: now.add(ServiceRequest.openDuration),
    ),
  );
  offers
    ..put(
      Offer(
        requestId: 'demo-client',
        artisanId: 'youssef',
        artisanName: 'Youssef Amrani',
        price: 250,
        etaMinutes: 30,
        message: 'J\'ai les pièces, je peux venir tout de suite.',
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
        requestId: 'demo-client',
        artisanId: 'karim',
        artisanName: 'Karim Benali',
        price: 220,
        etaMinutes: 45,
        message: '',
        status: OfferStatus.pending,
        createdAt: now,
        artisanLocation: const GeoLocation(lat: 35.7600, lng: -5.8000),
      ),
    );

  // Le compte artisan de démo (06 22 22 22 22) a une mission déjà acceptée.
  const demoArtisan = 'uid-+212622222222';
  final mission = ServiceRequest(
    id: 'demo-mission',
    clientId: 'client-demo',
    trade: Trade.plumbing,
    description: 'Chauffe-eau qui fuit dans la salle de bain',
    address: 'Avenue Mohammed VI, Malabata',
    location: const GeoLocation(lat: 35.7800, lng: -5.7820),
    when: const WhenNow(),
    clientPrice: 200,
    status: RequestStatus.open,
    createdAt: now,
    expiresAt: now.add(ServiceRequest.openDuration),
  );
  requests.addRequest(mission);
  final missionOffer = Offer(
    requestId: 'demo-mission',
    artisanId: demoArtisan,
    artisanName: 'Youssef Amrani',
    price: 220,
    etaMinutes: 30,
    message: '',
    status: OfferStatus.pending,
  );
  offers.put(missionOffer);
  requests.acceptOffer(mission, missionOffer, clientPhone: '+212600000009');

  // Démo admin : le compte 06 00 00 00 01 est administrateur, et un artisan
  // (Haitam) attend sa validation.
  final users = InMemoryUserRepository(artisans: artisans, autoApprove: true);
  users.createProfile(
    const AppUser(
      uid: 'haitam',
      role: UserRole.artisan,
      name: 'Haitam Rhaouate',
      phone: '+212600000002',
      district: 'Beni Makada',
    ),
  );
  // Fiche « en attente », remise après la création (validée d'office sinon).
  artisans.put(
    const ArtisanProfile(
      uid: 'haitam',
      trades: [Trade.plumbing, Trade.electricity],
      status: ArtisanStatus.pending,
      online: false,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        userRepositoryProvider.overrideWithValue(users),
        adminRepositoryProvider.overrideWithValue(
          InMemoryAdminRepository(
            users: users,
            artisans: artisans,
            requests: requests,
            admins: {'uid-+212600000001'},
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
              uid: 'demo-1',
              firstName: 'Youssef',
              trades: [Trade.plumbing],
              location: GeoLocation(lat: 35.782, lng: -5.79),
              ratingSum: 14,
              ratingCount: 3,
              jobsCount: 12,
              verified: true,
            ),
            NearbyArtisan(
              uid: 'demo-2',
              firstName: 'Karim',
              trades: [Trade.electricity, Trade.airConditioning],
              location: GeoLocation(lat: 35.77, lng: -5.8),
              jobsCount: 4,
            ),
            NearbyArtisan(
              uid: 'demo-3',
              firstName: 'Hassan',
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
      child: const MalemApp(),
    ),
  );
}
