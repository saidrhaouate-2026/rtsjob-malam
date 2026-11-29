import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/presentation/push_listener.dart';
import 'l10n/generated/app_localizations.dart';

class MalemApp extends ConsumerWidget {
  const MalemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    final locale = ref.watch(localeProvider);
    final choice = ref.watch(themeChoiceProvider);
    final theme = AppTheme.forMode(
      artisan: mode == AppMode.artisan,
      dark: switch (choice) {
        ThemeChoice.auto => null,
        ThemeChoice.light => false,
        ThemeChoice.dark => true,
      },
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: scaffoldMessengerKey,
      builder: (context, child) => PushListener(child: child!),
      // Le thème suit le mode (clair client, sombre artisan) sauf si
      // l'utilisateur a choisi « Clair » ou « Sombre » dans son profil.
      theme: theme,
      themeMode: ThemeMode.light,
      // Langues : l'arabe passe automatiquement l'écran de droite à gauche.
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
