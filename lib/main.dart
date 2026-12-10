import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/settings/app_settings.dart';
import 'core/config/build_flags.dart';
import 'core/time/server_clock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sur Android, la configuration vient de android/app/google-services.json
  // (fichier non publié sur GitHub).
  await Firebase.initializeApp();
  // App Check : prouve à Firebase que les demandes viennent de la vraie
  // application installée depuis Google Play (Play Integrity). Simple
  // mesure pour l'instant : l'obligation s'active plus tard dans la console.
  FirebaseAppCheck.instance
      .activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
      )
      .catchError((Object _) {});
  // Rapports d'erreurs : chaque plantage est envoyé à Firebase Crashlytics
  // (sauf pendant le développement), pour pouvoir le corriger vite.
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
  // Protection anti-fraude des SMS (reCAPTCHA) : on charge sa configuration
  // dès le démarrage, pour que l'envoi du code soit évalué correctement.
  if (!BuildFlags.testAuth) {
    FirebaseAuth.instance.initializeRecaptchaConfig().catchError(
      (Object e, StackTrace s) => crashlytics.recordError(e, s),
    );
  }
  if (BuildFlags.testAuth) {
    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
  }
  // Mesure l'écart avec l'heure officielle (sans bloquer le démarrage).
  final clock = ServerClock();
  clock.sync();
  // Langue et thème choisis la dernière fois.
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        serverClockProvider.overrideWithValue(clock),
        settingsStoreProvider.overrideWithValue(PrefsSettingsStore(prefs)),
        introEnabledProvider.overrideWithValue(true),
      ],
      child: const MalemApp(),
    ),
  );
}
