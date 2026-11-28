import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/build_flags.dart';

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
  runApp(const ProviderScope(child: MalemApp()));
}
