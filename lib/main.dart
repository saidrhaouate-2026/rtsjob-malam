import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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
      ],
      child: const MalemApp(),
    ),
  );
}
