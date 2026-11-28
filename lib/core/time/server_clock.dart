import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Heure « officielle » (celle des serveurs), indépendante de l'horloge du
/// téléphone, qui peut être fausse de plusieurs minutes ou d'une heure.
class ServerClock {
  /// Écart entre l'heure des serveurs et celle du téléphone.
  Duration offset = Duration.zero;

  DateTime now() => DateTime.now().add(offset);

  /// Mesure l'écart grâce à l'heure renvoyée par un serveur web.
  /// En cas d'échec, on garde l'heure du téléphone.
  Future<void> sync() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final sentAt = DateTime.now();
      final req = await client.headUrl(Uri.parse('https://www.google.com'));
      final res = await req.close();
      final server = res.headers.date;
      if (server == null) return;
      final latency = DateTime.now().difference(sentAt) ~/ 2;
      offset = server.add(latency).difference(DateTime.now());
    } catch (_) {
      // Pas de réseau : on réessaiera au prochain envoi.
    } finally {
      client.close(force: true);
    }
  }

  /// Écart mesuré à partir d'une date fixée par le serveur (ex. createdAt).
  void calibrate(DateTime serverTime, DateTime localTime) {
    offset = serverTime.difference(localTime);
  }
}

final serverClockProvider = Provider<ServerClock>((ref) => ServerClock());
