import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/profile/domain/app_user.dart';
import '../../features/profile/presentation/profile_providers.dart';

/// Réglages gardés sur le téléphone (langue, thème).
abstract class SettingsStore {
  String? read(String key);
  void write(String key, String value);
}

/// En mémoire (tests, démo) : rien n'est gardé après fermeture.
class MemorySettingsStore implements SettingsStore {
  final _values = <String, String>{};
  @override
  String? read(String key) => _values[key];
  @override
  void write(String key, String value) => _values[key] = value;
}

/// Sur le téléphone (shared_preferences), chargé au démarrage dans main.dart.
class PrefsSettingsStore implements SettingsStore {
  PrefsSettingsStore(this._prefs);
  final SharedPreferences _prefs;
  @override
  String? read(String key) => _prefs.getString(key);
  @override
  void write(String key, String value) => _prefs.setString(key, value);
}

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => MemorySettingsStore(),
);

/// Choix du thème : automatique (clair en mode client, sombre en mode
/// artisan), toujours clair, ou toujours sombre.
enum ThemeChoice { auto, light, dark }

class ThemeChoiceNotifier extends Notifier<ThemeChoice> {
  static const _key = 'theme';

  @override
  ThemeChoice build() {
    final saved = ref.read(settingsStoreProvider).read(_key);
    return ThemeChoice.values.firstWhere(
      (t) => t.name == saved,
      orElse: () => ThemeChoice.auto,
    );
  }

  void set(ThemeChoice choice) {
    state = choice;
    ref.read(settingsStoreProvider).write(_key, choice.name);
  }
}

final themeChoiceProvider = NotifierProvider<ThemeChoiceNotifier, ThemeChoice>(
  ThemeChoiceNotifier.new,
);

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
    // Un artisan qui s'est connecté par la carte « Client » arrive en mode client.
    final chosen = ref.read(pendingRoleProvider);
    if (role == UserRole.artisan && chosen != UserRole.client) {
      return AppMode.artisan;
    }
    return AppMode.client;
  }

  void set(AppMode mode) => state = mode;
}

final appModeProvider = NotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);

/// Langue choisie par l'utilisateur (français par défaut).
class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'locale';

  @override
  Locale build() {
    final saved = ref.read(settingsStoreProvider).read(_key);
    return saved == 'ar' ? const Locale('ar') : const Locale('fr');
  }

  void set(Locale locale) {
    if (!supportedLocales.contains(locale)) return;
    state = locale;
    ref.read(settingsStoreProvider).write(_key, locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// Présentation (3 pages) au tout premier lancement. Activée dans main.dart
/// seulement : les tests et la démo arrivent directement à l'accueil.
final introEnabledProvider = Provider<bool>((ref) => false);

class IntroSeenNotifier extends Notifier<bool> {
  static const _key = 'introSeen';

  @override
  bool build() =>
      !ref.watch(introEnabledProvider) ||
      ref.read(settingsStoreProvider).read(_key) == '1';

  void markSeen() {
    state = true;
    ref.read(settingsStoreProvider).write(_key, '1');
  }
}

final introSeenProvider = NotifierProvider<IntroSeenNotifier, bool>(
  IntroSeenNotifier.new,
);
