import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/requests/data/location_service.dart';

void main() {
  test('l’adresse est cherchée dans la ville du client', () {
    expect(
      addressQuery('Route de Rabat', 'Tanger'),
      'Route de Rabat, Tanger, Maroc',
    );
    expect(
      addressQuery('Bd Zerktouni', 'Casablanca'),
      'Bd Zerktouni, Casablanca, Maroc',
    );
    expect(
      addressQuery('Malabata, Tanger', 'Tanger'),
      'Malabata, Tanger, Maroc'
          .replaceFirst(', Tanger, Maroc', ', Maroc')
          .replaceFirst('Malabata, Maroc', 'Malabata, Tanger, Maroc'),
    );
    expect(addressQuery('Rue Talaa, Fès', 'Fès'), 'Rue Talaa, Fès, Maroc');
    expect(addressQuery('Rue Talaa, Fes', 'Fès'), 'Rue Talaa, Fes, Maroc');
    expect(addressQuery('حي مسنانة طنجة', 'Tanger'), 'حي مسنانة طنجة, Maroc');
  });
}
