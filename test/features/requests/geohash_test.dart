import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/requests/domain/geohash.dart';

void main() {
  test('exemple de référence (Wikipédia)', () {
    expect(Geohash.encode(57.64911, 10.40744, precision: 11), 'u4pruydqqvj');
  });

  test('précision par défaut : 9 caractères', () {
    expect(Geohash.encode(33.5731, -7.5898), hasLength(9));
  });

  test('deux points proches à Casablanca partagent le même début', () {
    final a = Geohash.encode(33.5850, -7.6326); // Maârif
    final b = Geohash.encode(33.5860, -7.6316); // ~150 m plus loin
    expect(a.substring(0, 5), b.substring(0, 5));
  });

  test('deux villes différentes n’ont pas le même début', () {
    final casa = Geohash.encode(33.5731, -7.5898);
    final rabat = Geohash.encode(34.0209, -6.8416);
    expect(casa.substring(0, 4), isNot(rabat.substring(0, 4)));
  });
}
