import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../offers/data/offer_repository.dart';
import '../../offers/domain/offer.dart';
import '../../requests/domain/service_request.dart';
import '../../moderation/presentation/moderation_providers.dart';
import '../../requests/presentation/request_providers.dart';
import '../data/artisan_repository.dart';
import '../domain/artisan_profile.dart';

final artisanRepositoryProvider = Provider<ArtisanRepository>(
  (ref) => FirestoreArtisanRepository(FirebaseFirestore.instance),
);

final offerRepositoryProvider = Provider<OfferRepository>(
  (ref) => FirestoreOfferRepository(FirebaseFirestore.instance),
);

/// Fiche artisan de l'utilisateur connecté.
final currentArtisanProvider = StreamProvider<ArtisanProfile?>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(artisanRepositoryProvider).watch(uid);
});

/// Demandes ouvertes des métiers de l'artisan (avant le filtre de distance).
/// Vide tant que l'artisan n'est pas validé et disponible.
final openRequestsForArtisanProvider = StreamProvider<List<ServiceRequest>>((
  ref,
) {
  final artisan = ref.watch(currentArtisanProvider).value;
  if (artisan == null || !artisan.isApproved || !artisan.online) {
    return Stream.value(const []);
  }
  // Les clients que l'artisan a bloqués n'apparaissent plus.
  final blocked = ref.watch(blockedIdsProvider);
  return ref
      .watch(requestRepositoryProvider)
      .watchOpen(artisan.trades)
      .map(
        (l) => [
          for (final r in l)
            if (!blocked.contains(r.clientId)) r,
        ],
      );
});

/// L'offre de l'artisan connecté sur une demande.
final myOfferProvider = StreamProvider.family<Offer?, String>((ref, requestId) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(offerRepositoryProvider).watchMine(requestId, uid);
});

/// Missions attribuées à l'artisan connecté (offre acceptée par le client).
final assignedToMeProvider = StreamProvider<List<ServiceRequest>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(requestRepositoryProvider).watchAssignedTo(uid);
});

/// Toutes les offres d'une demande (côté client), en temps réel.
final offersForRequestProvider = StreamProvider.family<List<Offer>, String>(
  (ref, requestId) =>
      ref.watch(offerRepositoryProvider).watchForRequest(requestId),
);
