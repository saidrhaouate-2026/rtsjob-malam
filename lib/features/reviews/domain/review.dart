/// Avis laissé après une intervention (`reviews/{requestId}_{fromUid}` :
/// une seule note par personne et par intervention).
class Review {
  const Review({
    required this.requestId,
    required this.fromUid,
    required this.toUid,
    required this.stars,
    this.comment = '',
    this.createdAt,
  });

  final String requestId;
  final String fromUid;
  final String toUid;
  final int stars;
  final String comment;
  final DateTime? createdAt;

  static String idFor(String requestId, String fromUid) =>
      '${requestId}_$fromUid';

  String get id => idFor(requestId, fromUid);
}

abstract final class ReviewRules {
  static const commentMax = 300;

  static bool isValid(int stars, String comment) =>
      stars >= 1 && stars <= 5 && comment.trim().length <= commentMax;
}

/// Nouvelle moyenne de l'artisan après une note (somme et nombre d'avis).
/// Le même calcul est refait par les règles de sécurité.
class RatingUpdate {
  const RatingUpdate({
    required this.ratingSum,
    required this.ratingCount,
    required this.rating,
  });

  final int ratingSum;
  final int ratingCount;
  final double rating;

  factory RatingUpdate.after({
    required int sum,
    required int count,
    required int stars,
  }) {
    final newSum = sum + stars;
    final newCount = count + 1;
    return RatingUpdate(
      ratingSum: newSum,
      ratingCount: newCount,
      rating: newSum / newCount,
    );
  }
}
