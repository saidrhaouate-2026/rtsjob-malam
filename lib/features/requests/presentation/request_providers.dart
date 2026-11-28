import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/server_clock.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/location_service.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';

final requestRepositoryProvider = Provider<RequestRepository>(
  (ref) => FirestoreRequestRepository(
    FirebaseFirestore.instance,
    ref.watch(serverClockProvider),
  ),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);

/// Une demande précise, mise à jour en temps réel.
final requestProvider = StreamProvider.family<ServiceRequest?, String>(
  (ref, id) => ref.watch(requestRepositoryProvider).watch(id),
);

/// Dernière demande du client connecté.
final latestRequestProvider = StreamProvider<ServiceRequest?>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(requestRepositoryProvider).watchLatestForClient(uid);
});

/// Heure actuelle, recalée sur celle des serveurs (remplaçable dans les tests).
final clockProvider = Provider<DateTime Function()>(
  (ref) => ref.watch(serverClockProvider).now,
);

/// Code de début d'une demande (le client seulement).
final startCodeProvider = StreamProvider.family<String?, String>(
  (ref, id) => ref.watch(requestRepositoryProvider).watchStartCode(id),
);
