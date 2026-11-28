import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sur Android, la configuration vient de android/app/google-services.json
  // (fichier non publié sur GitHub).
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: MalemApp()));
}
