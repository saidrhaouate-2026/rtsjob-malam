import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Les deux modes de l'application (CLAUDE.md §2).
enum AppMode { client, artisan }

/// Langues proposées. La darija viendra plus tard.
const supportedLocales = [Locale('fr'), Locale('ar')];

/// Mode actif : il choisit le thème (clair pour le client, sombre pour l'artisan).
class AppModeNotifier extends Notifier<AppMode> {
  @override
  AppMode build() => AppMode.client;

  void set(AppMode mode) => state = mode;
}

final appModeProvider =
    NotifierProvider<AppModeNotifier, AppMode>(AppModeNotifier.new);

/// Langue choisie par l'utilisateur (français par défaut).
/// Elle sera enregistrée dans le profil à l'étape 2.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('fr');

  void set(Locale locale) {
    if (supportedLocales.contains(locale)) state = locale;
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
