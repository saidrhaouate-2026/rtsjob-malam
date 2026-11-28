import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/domain/app_user.dart';
import '../../features/profile/presentation/profile_providers.dart';

/// Les deux modes de l'application (CLAUDE.md §2).
enum AppMode { client, artisan }

/// Langues proposées. La darija viendra plus tard.
const supportedLocales = [Locale('fr'), Locale('ar')];

/// Mode actif : il choisit le thème (clair pour le client, sombre pour l'artisan).
/// Au démarrage, il suit le rôle du profil ; un artisan peut ensuite passer
/// en mode client et revenir.
class AppModeNotifier extends Notifier<AppMode> {
  @override
  AppMode build() {
    final role = ref.watch(currentUserProvider.select((u) => u.value?.role));
    return role == UserRole.artisan ? AppMode.artisan : AppMode.client;
  }

  void set(AppMode mode) => state = mode;
}

final appModeProvider = NotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);

/// Langue choisie par l'utilisateur (français par défaut).
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('fr');

  void set(Locale locale) {
    if (supportedLocales.contains(locale)) state = locale;
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
