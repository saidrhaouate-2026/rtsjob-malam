import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/user_repository.dart';
import '../domain/app_user.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => FirestoreUserRepository(FirebaseFirestore.instance),
);

/// Profil de l'utilisateur connecté (null = pas connecté ou profil pas créé).
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Rôle choisi pendant l'inscription, avant la création du profil.
class PendingRoleNotifier extends Notifier<UserRole?> {
  @override
  UserRole? build() => null;

  void set(UserRole? role) => state = role;
}

final pendingRoleProvider = NotifierProvider<PendingRoleNotifier, UserRole?>(
  PendingRoleNotifier.new,
);
