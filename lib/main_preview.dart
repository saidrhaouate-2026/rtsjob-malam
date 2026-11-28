import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/dev/fake_repositories.dart';
import 'features/auth/presentation/auth_providers.dart';
import 'features/profile/presentation/profile_providers.dart';
import 'features/requests/presentation/request_providers.dart';

/// Version de démonstration SANS Firebase (code SMS : 123456).
/// Lancement : flutter run -t lib/main_preview.dart
void main() {
  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        userRepositoryProvider.overrideWithValue(InMemoryUserRepository()),
        requestRepositoryProvider.overrideWithValue(
          InMemoryRequestRepository(),
        ),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
      ],
      child: const MalemApp(),
    ),
  );
}
