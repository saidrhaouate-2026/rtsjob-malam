import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/profile/domain/app_user.dart';

void main() {
  test('toMap / fromMap conservent les données', () {
    const user = AppUser(
      uid: 'u1',
      role: UserRole.artisan,
      name: 'Youssef',
      phone: '+212612345678',
      district: 'Maârif',
    );
    final back = AppUser.fromMap('u1', user.toMap());
    expect(back.role, UserRole.artisan);
    expect(back.name, 'Youssef');
    expect(back.phone, '+212612345678');
    expect(back.city, 'Casablanca');
    expect(back.district, 'Maârif');
    expect(user.toMap()['role'], 'artisan');
  });

  test('un rôle inconnu devient client', () {
    expect(UserRole.fromId('admin'), UserRole.client);
    expect(UserRole.fromId(null), UserRole.client);
  });

  test('validation du nom et du quartier', () {
    expect(ProfileValidation.isValidName('A'), isFalse);
    expect(ProfileValidation.isValidName('  Sara  '), isTrue);
    expect(ProfileValidation.isValidName('x' * 51), isFalse);
    expect(ProfileValidation.isValidDistrict('   '), isFalse);
    expect(ProfileValidation.isValidDistrict('Hay Hassani'), isTrue);
  });
}
