import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/trades/domain/trade.dart';
import 'package:malem/features/trades/domain/trade_search.dart';

void main() {
  final labels = {for (final t in Trade.values) t: t.name};

  test('besoin courant → bon métier en premier', () {
    expect(
      TradeSearch.search('fuite sous l’évier', labels).first,
      Trade.plumbing,
    );
    expect(
      TradeSearch.search('Prise qui ne marche plus', labels).first,
      Trade.electricity,
    );
    expect(TradeSearch.search('clim', labels).first, Trade.airConditioning);
    expect(
      TradeSearch.search('zellige salle de bain', labels).first,
      Trade.tiling,
    );
    expect(TradeSearch.search('déménagement', labels).first, Trade.moving);
    expect(
      TradeSearch.search('Machine à laver en panne', labels).first,
      Trade.appliances,
    );
  });

  test('arabe et darija', () {
    expect(TradeSearch.search('زليج', labels).first, Trade.tiling);
    expect(
      TradeSearch.search('كليماتيزور', labels).first,
      Trade.airConditioning,
    );
  });

  test('trop court ou inconnu : rien', () {
    expect(TradeSearch.search('a', labels), isEmpty);
    expect(TradeSearch.search('xyzxyz', labels), isEmpty);
  });
}
