import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/media_services.dart';

final mediaCaptureProvider = Provider<MediaCapture>(
  (ref) => DeviceMediaCapture(),
);

final mediaStorageProvider = Provider<MediaStorage>(
  (ref) => FirebaseMediaStorage(FirebaseStorage.instance),
);

/// Adresse de lecture d'un fichier (gardée en mémoire le temps de l'écran).
final mediaUrlProvider = FutureProvider.family<String, String>((ref, path) {
  // Sans Firebase (tests, démo web), pas d'adresse.
  try {
    Firebase.app();
  } catch (_) {
    return Future.value('');
  }
  return ref.watch(mediaStorageProvider).downloadUrl(path);
});
