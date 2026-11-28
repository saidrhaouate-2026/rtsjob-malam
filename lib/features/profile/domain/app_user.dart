/// Rôle choisi à l'inscription (`users/{uid}.role`).
enum UserRole {
  client,
  artisan;

  static UserRole fromId(Object? value) =>
      value == 'artisan' ? UserRole.artisan : UserRole.client;
}

/// Ville par défaut (ville de lancement).
const launchCity = 'Tanger';

/// Profil d'un utilisateur : document `users/{uid}` (CLAUDE.md §4).
class AppUser {
  const AppUser({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    this.city = launchCity,
    this.district = '',
    this.photoUrl,
    this.createdAt,
  });

  final String uid;
  final UserRole role;
  final String name;
  final String phone;
  final String city;
  final String district;
  final String? photoUrl;
  final DateTime? createdAt;

  /// Champs modifiables par l'utilisateur lui-même.
  /// `createdAt` est ajouté par le serveur au moment de la création.
  Map<String, Object?> toMap() => {
    'role': role.name,
    'name': name,
    'phone': phone,
    'city': city,
    'district': district,
    'photoUrl': photoUrl,
  };

  factory AppUser.fromMap(
    String uid,
    Map<String, Object?> map, {
    DateTime? createdAt,
  }) => AppUser(
    uid: uid,
    role: UserRole.fromId(map['role']),
    name: (map['name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    city: (map['city'] as String?) ?? launchCity,
    district: (map['district'] as String?) ?? '',
    photoUrl: map['photoUrl'] as String?,
    createdAt: createdAt,
  );

  AppUser copyWith({
    String? name,
    String? city,
    String? district,
    String? Function()? photoUrl,
  }) => AppUser(
    uid: uid,
    role: role,
    name: name ?? this.name,
    phone: phone,
    city: city ?? this.city,
    district: district ?? this.district,
    photoUrl: photoUrl == null ? this.photoUrl : photoUrl(),
    createdAt: createdAt,
  );
}

/// Règles de saisie du profil (partagées par le formulaire et les tests).
abstract final class ProfileValidation {
  static const nameMin = 2;
  static const nameMax = 50;
  static const districtMax = 60;

  static bool isValidName(String value) {
    final v = value.trim();
    return v.length >= nameMin && v.length <= nameMax;
  }

  static bool isValidDistrict(String value) {
    final v = value.trim();
    return v.isNotEmpty && v.length <= districtMax;
  }
}
