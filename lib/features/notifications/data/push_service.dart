import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

/// Notification reçue pendant que l'application est ouverte.
class ForegroundPush {
  const ForegroundPush({required this.title, required this.body, this.route});

  final String title;
  final String body;

  /// Écran à ouvrir (ex. /client/request/abc), envoyé par les Cloud Functions.
  final String? route;
}

/// Notifications push (Firebase Cloud Messaging).
abstract class PushService {
  /// Demande l'autorisation et renvoie le jeton de l'appareil (ou null).
  Future<String?> init();

  Stream<String> get onTokenRefresh;

  /// Écran à ouvrir quand l'utilisateur touche une notification.
  Stream<String> get onOpenRoute;

  /// Notifications reçues application ouverte.
  Stream<ForegroundPush> get onForeground;
}

class FirebasePushService implements PushService {
  FirebasePushService(this._fcm);

  final FirebaseMessaging _fcm;
  final _openRoutes = StreamController<String>.broadcast();
  bool _initialized = false;

  @override
  Future<String?> init() async {
    if (!_initialized) {
      _initialized = true;
      // Notification touchée alors que l'application était en arrière-plan.
      FirebaseMessaging.onMessageOpenedApp.listen(_handleOpen);
      // … ou fermée : on la récupère au démarrage.
      final initial = await _fcm.getInitialMessage();
      if (initial != null) {
        // Laisse le temps à l'écran d'accueil de s'afficher.
        Future.delayed(const Duration(seconds: 1), () => _handleOpen(initial));
      }
    }
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return null;
    }
    // Jeton classique, celui que les Cloud Functions (Admin SDK) savent
    // utiliser. La nouvelle méthode register()/onRegistered renvoie un autre
    // type d'identifiant : on garde la méthode éprouvée.
    try {
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  void _handleOpen(RemoteMessage m) {
    final route = m.data['route'];
    if (route is String && route.startsWith('/')) _openRoutes.add(route);
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<String> get onOpenRoute => _openRoutes.stream;

  @override
  Stream<ForegroundPush> get onForeground => FirebaseMessaging.onMessage
      .where((m) => m.notification != null)
      .map(
        (m) => ForegroundPush(
          title: m.notification!.title ?? '',
          body: m.notification!.body ?? '',
          route: m.data['route'] as String?,
        ),
      );
}

/// Version sans effet (tests, démo web).
class NoopPushService implements PushService {
  @override
  Future<String?> init() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<String> get onOpenRoute => const Stream.empty();

  @override
  Stream<ForegroundPush> get onForeground => const Stream.empty();
}
