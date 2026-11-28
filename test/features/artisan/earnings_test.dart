import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/artisan/domain/earnings.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/trades/domain/trade.dart';

ServiceRequest mission(
  String id,
  DateTime? doneAt,
  int price, {
  RequestStatus status = RequestStatus.done,
}) => ServiceRequest(
  id: id,
  clientId: 'c',
  trade: Trade.plumbing,
  description: 'x',
  address: 'a',
  location: null,
  when: const WhenNow(),
  clientPrice: null,
  status: status,
  expiresAt: DateTime(2026),
  agreedPrice: price,
  doneAt: doneAt,
);

void main() {
  // Jeudi 10 décembre 2026 : la semaine commence le lundi 7.
  final now = DateTime(2026, 12, 10, 15);

  test('gains de la semaine et du mois', () {
    final e = Earnings.from([
      mission('a', DateTime(2026, 12, 7, 0, 0), 200), // lundi 00:00 : inclus
      mission('b', DateTime(2026, 12, 9), 150),
      mission('c', DateTime(2026, 12, 6, 23, 59), 100), // dimanche : mois seul
      mission('d', DateTime(2026, 11, 30), 500), // mois précédent
      mission('e', null, 300), // pas de date
      mission('f', DateTime(2026, 12, 9), 80, status: RequestStatus.onSite),
    ], now);
    expect(e.week, 350);
    expect(e.weekJobs, 2);
    expect(e.month, 450);
    expect(e.monthJobs, 3);
  });

  test('semaine à cheval sur deux mois', () {
    final e = Earnings.from([
      mission('a', DateTime(2026, 11, 30), 120),
    ], DateTime(2026, 12, 2));
    expect(e.week, 120);
    expect(e.month, 0);
  });

  test('règles de la présentation', () {
    expect(ArtisanAboutRules.isValid('Bonjour', 10), isTrue);
    expect(ArtisanAboutRules.isValid('x' * 301, 10), isFalse);
    expect(ArtisanAboutRules.isValid('', 61), isFalse);
    expect(ArtisanAboutRules.isValid('', -1), isFalse);
  });
}
