import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/requests/domain/geohash.dart';

void main() {
  test('exemple de référence (Wikipédia)', () {
    expect(Geohash.encode(57.64911, 10.40744, precision: 11), 'u4pruydqqvj');
  });

  test('précision par défaut : 9 caractères', () {
    expect(Geohash.encode(35.7595, -5.8340), hasLength(9));
  });

  test('deux points proches à Tanger partagent le même début', () {
    final a = Geohash.encode(35.7780, -5.7870); // Malabata
    final b = Geohash.encode(35.7790, -5.7860); // ~140 m plus loin
    expect(a.substring(0, 5), b.substring(0, 5));
  });

  test('deux villes différentes n’ont pas le même début', () {
    final tanger = Geohash.encode(35.7595, -5.8340);
    final rabat = Geohash.encode(34.0209, -6.8416);
    expect(tanger.substring(0, 4), isNot(rabat.substring(0, 4)));
  });
}
