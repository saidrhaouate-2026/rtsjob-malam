/// Motif d'un signalement. [id] = valeur enregistrée dans Firestore
/// (recopiée dans firestore.rules).
enum ReportReason {
  behavior('behavior'),
  fraud('fraud'),
  offensive('offensive'),
  fake('fake'),
  noShow('noShow'),
  other('other');

  const ReportReason(this.id);
  final String id;

  static ReportReason fromId(Object? id) =>
      values.firstWhere((r) => r.id == id, orElse: () => other);
}

/// Ce qui est signalé : une personne, un avis, une demande.
enum ReportKind {
  user('user'),
  review('review'),
  request('request');

  const ReportKind(this.id);
  final String id;

  static ReportKind fromId(Object? id) =>
      values.firstWhere((k) => k.id == id, orElse: () => user);
}

class Report {
  const Report({
    required this.id,
    required this.fromUid,
    required this.targetUid,
    required this.targetName,
    required this.kind,
    required this.reason,
    this.refId,
    this.comment = '',
    this.createdAt,
    this.resolved = false,
  });

  final String id;
  final String fromUid;
  final String targetUid;
  final String targetName;
  final ReportKind kind;
  final ReportReason reason;

  /// Demande ou avis concerné, s'il y en a un.
  final String? refId;
  final String comment;
  final DateTime? createdAt;
  final bool resolved;

  static const commentMax = 300;
}

/// Personne bloquée par l'utilisateur.
class BlockedUser {
  const BlockedUser({required this.uid, required this.name});

  final String uid;
  final String name;

  /// Identifiant du document : bloqueur_bloqué.
  static String docId(String blocker, String blocked) => '${blocker}_$blocked';
}
