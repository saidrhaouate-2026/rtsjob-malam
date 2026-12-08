/// Type de retour envoyé depuis « Signaler un problème ».
/// [id] = valeur enregistrée dans Firestore (recopiée dans firestore.rules).
enum FeedbackKind {
  bug('bug'),
  idea('idea'),
  other('other');

  const FeedbackKind(this.id);
  final String id;

  static FeedbackKind fromId(Object? id) =>
      values.firstWhere((k) => k.id == id, orElse: () => other);
}

/// Un retour d'utilisateur (problème, idée…), lu par l'admin.
class UserFeedback {
  const UserFeedback({
    required this.id,
    required this.fromUid,
    required this.kind,
    required this.message,
    this.photo,
    this.appVersion = '',
    this.platform = '',
    this.role = '',
    this.createdAt,
    this.resolved = false,
  });

  final String id;
  final String fromUid;
  final FeedbackKind kind;
  final String message;

  /// Capture d'écran (chemin Storage feedback/{uid}/…), facultative.
  final String? photo;
  final String appVersion;
  final String platform;
  final String role;
  final DateTime? createdAt;
  final bool resolved;

  /// Longueurs acceptées (recopiées dans firestore.rules).
  static const minLength = 10;
  static const maxLength = 1000;
}
