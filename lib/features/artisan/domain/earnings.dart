import '../../requests/domain/service_request.dart';

/// Gains d'un artisan (interventions terminées, prix convenu, en DH).
class Earnings {
  const Earnings({
    required this.week,
    required this.weekJobs,
    required this.month,
    required this.monthJobs,
  });

  final int week;
  final int weekJobs;
  final int month;
  final int monthJobs;

  /// Semaine du lundi 00:00 à maintenant ; mois du 1er à maintenant.
  factory Earnings.from(List<ServiceRequest> missions, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(now.year, now.month);
    var week = 0, weekJobs = 0, month = 0, monthJobs = 0;
    for (final r in missions) {
      final at = r.doneAt;
      if (r.status != RequestStatus.done || at == null) continue;
      final price = r.agreedPrice ?? 0;
      if (!at.isBefore(weekStart)) {
        week += price;
        weekJobs++;
      }
      if (!at.isBefore(monthStart)) {
        month += price;
        monthJobs++;
      }
    }
    return Earnings(
      week: week,
      weekJobs: weekJobs,
      month: month,
      monthJobs: monthJobs,
    );
  }
}

abstract final class ArtisanAboutRules {
  static const bioMax = 300;
  static const yearsMax = 60;
  static const portfolioMax = 6;

  static bool isValid(String bio, int years) =>
      bio.trim().length <= bioMax && years >= 0 && years <= yearsMax;
}
