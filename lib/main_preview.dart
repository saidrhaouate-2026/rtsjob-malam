import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/dev/fake_repositories.dart';
import 'features/artisan/presentation/artisan_providers.dart';
import 'features/auth/presentation/auth_providers.dart';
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

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        userRepositoryProvider.overrideWithValue(
          InMemoryUserRepository(artisans: artisans, autoApprove: true),
        ),
        requestRepositoryProvider.overrideWithValue(requests),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        artisanRepositoryProvider.overrideWithValue(artisans),
        offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
      ],
      child: const MalemApp(),
    ),
  );
}
