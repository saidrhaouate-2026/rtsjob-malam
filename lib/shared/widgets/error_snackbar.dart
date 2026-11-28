import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

/// Code technique d'une erreur (ex. « permission-denied »), pour le diagnostic.
String errorCode(Object error) => switch (error) {
  FirebaseException(:final code) => code,
  _ => error.runtimeType.toString(),
};

/// Message d'erreur clair + code technique en petit, sur deux lignes.
void showErrorSnackBar(
  ScaffoldMessengerState messenger,
  String message,
  Object error,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 4),
            Text(
              errorCode(error),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
}
