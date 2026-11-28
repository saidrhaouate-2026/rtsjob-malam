import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/auth/domain/phone_number.dart';

void main() {
  group('MoroccanPhone.normalize', () {
    const expected = '+212612345678';
    for (final input in [
      '0612345678',
      '612345678',
      '06 12 34 56 78',
      '06-12-34-56-78',
      '+212612345678',
      '+212 6 12 34 56 78',
      '00212612345678',
      '+2120612345678',
    ]) {
      test('accepte « $input »', () {
        expect(MoroccanPhone.normalize(input), expected);
      });
    }

    test('accepte les numéros en 07', () {
      expect(MoroccanPhone.normalize('0712345678'), '+212712345678');
    });

    test('accepte le numéro de test Firebase', () {
      expect(MoroccanPhone.normalize('600000001'), '+212600000001');
    });

    for (final input in [
      '',
      '0522123456', // fixe : ne reçoit pas de SMS
      '061234567', // trop court
      '06123456789', // trop long
      '+33612345678', // France
      '0812345678',
      'abc',
      '06+12345678',
    ]) {
      test('refuse « $input »', () {
        expect(MoroccanPhone.normalize(input), isNull);
      });
    }
  });

  test('format pour l’affichage', () {
    expect(MoroccanPhone.format('+212612345678'), '+212 6 12 34 56 78');
    expect(MoroccanPhone.format('bizarre'), 'bizarre');
  });
}
