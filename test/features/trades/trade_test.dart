import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/profile/domain/moroccan_city.dart';
import 'package:malem/features/trades/domain/trade.dart';

/// Contenu d'une liste `function name() { return [ ... ]; }` de firestore.rules.
List<String> rulesList(String name) {
  final rules = File('firestore.rules').readAsStringSync();
  final body = RegExp(
    'function $name\\(\\) \\{\\s*return \\[(.*?)\\];',
    dotAll: true,
  ).firstMatch(rules)!.group(1)!;
  return [
    for (final m in RegExp('"([^"]+)"|\'([^\']+)\'').allMatches(body))
      m.group(1) ?? m.group(2)!,
  ];
}

void main() {
  test('16 métiers avec des identifiants Firestore uniques', () {
    expect(Trade.values, hasLength(16));
    expect(Trade.values.map((t) => t.id).toSet(), hasLength(16));
    expect(Trade.featured, hasLength(6));
  });

  test('fromId retrouve le métier ou renvoie null', () {
    expect(Trade.fromId('plomberie'), Trade.plumbing);
    expect(Trade.fromId('demenagement'), Trade.moving);
    expect(Trade.fromId('inconnu'), isNull);
    expect(Trade.fromId(null), isNull);
  });

  test('les règles Firestore connaissent les mêmes métiers et villes', () {
    expect(rulesList('tradeIds'), [for (final t in Trade.values) t.id]);
    expect(rulesList('cityIds'), [for (final c in MoroccanCity.all) c.id]);
  });

  test('villes : Tanger en premier, noms uniques, traduction arabe', () {
    expect(MoroccanCity.all.first.id, 'Tanger');
    expect(
      MoroccanCity.all.map((c) => c.id).toSet(),
      hasLength(MoroccanCity.all.length),
    );
    expect(MoroccanCity.fromId('Fès')!.label('ar'), 'فاس');
    expect(MoroccanCity.fromId('Paris'), isNull);
  });
}
