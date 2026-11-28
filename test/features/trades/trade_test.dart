import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/trades/domain/trade.dart';

void main() {
  test('6 métiers avec des identifiants Firestore uniques', () {
    expect(Trade.values, hasLength(6));
    expect(Trade.values.map((t) => t.id).toSet(), hasLength(6));
  });

  test('fromId retrouve le métier ou renvoie null', () {
    expect(Trade.fromId('plomberie'), Trade.plumbing);
    expect(Trade.fromId('electricite'), Trade.electricity);
    expect(Trade.fromId('inconnu'), isNull);
    expect(Trade.fromId(null), isNull);
  });
}
