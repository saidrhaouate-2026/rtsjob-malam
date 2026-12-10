/// Chiffres clés pour l'administrateur (onglet « Stats »).
class AdminStats {
  const AdminStats({
    required this.usersTotal,
    required this.usersToday,
    required this.usersWeek,
    required this.requestsToday,
    required this.requestsWeek,
    required this.matchedTotal,
    required this.doneTotal,
    required this.artisansApproved,
    required this.artisansPending,
    required this.artisansOnline,
    required this.feedbackOpen,
    required this.reportsOpen,
  });

  final int usersTotal;
  final int usersToday;
  final int usersWeek;
  final int requestsToday;
  final int requestsWeek;

  /// Demandes où le client a choisi un artisan (acceptée → terminée).
  final int matchedTotal;
  final int doneTotal;
  final int artisansApproved;
  final int artisansPending;

  /// Artisans validés et « Disponible » en ce moment.
  final int artisansOnline;
  final int feedbackOpen;
  final int reportsOpen;
}

/// Début de la journée (minuit, heure du téléphone) et des 7 derniers jours.
({DateTime today, DateTime week}) statsPeriods(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return (today: today, week: today.subtract(const Duration(days: 6)));
}

/// Statuts comptés comme « mise en relation » (un artisan a été choisi).
const matchedStatuses = ['assigned', 'on_the_way', 'on_site', 'done'];
