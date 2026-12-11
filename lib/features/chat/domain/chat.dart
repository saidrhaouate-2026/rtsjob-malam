/// Discussion entre le client et un artisan, à propos d'une demande.
///
/// Rangement dans Firestore :
///   requests/{requestId}/chats/{artisanId}             → [ChatThread]
///   requests/{requestId}/chats/{artisanId}/messages/…  → [ChatMessage]
library;

/// Un message : texte, photo ou vocal (au moins un des trois).
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.from,
    this.text,
    this.photo,
    this.voice,
    this.voiceSeconds,
    this.createdAt,
  });

  final String id;

  /// uid de l'expéditeur (le client ou l'artisan).
  final String from;
  final String? text;

  /// Chemins dans Firebase Storage (chats/{requestId}/{artisanId}/…).
  final String? photo;
  final String? voice;
  final int? voiceSeconds;

  /// Heure du serveur (null juste après l'envoi, le temps qu'elle arrive).
  final DateTime? createdAt;
}

/// Type du dernier message (pour l'aperçu dans la liste).
enum ChatKind { text, photo, voice }

/// Résumé d'une discussion : qui, et le dernier message.
class ChatThread {
  const ChatThread({
    required this.requestId,
    required this.artisanId,
    required this.clientId,
    required this.artisanName,
    this.lastText = '',
    this.lastKind = ChatKind.text,
    this.lastFrom,
    this.lastAt,
  });

  final String requestId;
  final String artisanId;
  final String clientId;
  final String artisanName;
  final String lastText;
  final ChatKind lastKind;
  final String? lastFrom;
  final DateTime? lastAt;

  /// Le dernier message vient de l'autre personne (réponse attendue).
  bool waitingFor(String uid) => lastFrom != null && lastFrom != uid;
}

abstract final class ChatRules {
  static const maxText = 1000;
  static const previewLength = 100;

  static String preview(String text) => text.length <= previewLength
      ? text
      : '${text.substring(0, previewLength - 1)}…';

  /// Message envoyable : un texte non vide (≤ 1000), une photo ou un vocal.
  static bool isValid({String? text, String? photo, String? voice}) {
    final t = text?.trim() ?? '';
    if (t.length > maxText) return false;
    return t.isNotEmpty || photo != null || voice != null;
  }
}
