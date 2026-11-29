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
    this.firstName = '',
    this.lastName = '',
    this.cin,
    this.city = launchCity,
    this.district = '',
    this.photoUrl,
    this.createdAt,
  });

  final String uid;
  final UserRole role;

  /// Nom affiché (« Prénom Nom »), recopié dans les offres.
  final String name;
  final String phone;
  final String firstName;
  final String lastName;

  /// Numéro de CIN (obligatoire pour un artisan, facultatif pour un client).
  /// Visible seulement par la personne et l'administrateur.
  final String? cin;
  final String city;
  final String district;
  final String? photoUrl;
  final DateTime? createdAt;

  /// Champs modifiables par l'utilisateur lui-même.
  /// `createdAt` est ajouté par le serveur au moment de la création.
  Map<String, Object?> toMap() => {
    'role': role.name,
    'name': name,
    'firstName': firstName,
    'lastName': lastName,
    'cin': ?cin,
    'phone': phone,
    'city': city,
    'district': district,
    'photoUrl': photoUrl,
  };

  factory AppUser.fromMap(
    String uid,
    Map<String, Object?> map, {
    DateTime? createdAt,
  }) {
    final name = (map['name'] as String?) ?? '';
    // Anciens profils : seulement « name » → découpé en prénom / nom.
    final parts = name.trim().split(RegExp(r'\s+'));
    return AppUser(
      uid: uid,
      role: UserRole.fromId(map['role']),
      name: name,
      firstName:
          (map['firstName'] as String?) ?? (parts.isEmpty ? '' : parts.first),
      lastName:
          (map['lastName'] as String?) ??
          (parts.length > 1 ? parts.skip(1).join(' ') : ''),
      cin: map['cin'] as String?,
      phone: (map['phone'] as String?) ?? '',
      city: (map['city'] as String?) ?? launchCity,
      district: (map['district'] as String?) ?? '',
      photoUrl: map['photoUrl'] as String?,
      createdAt: createdAt,
    );
  }

  AppUser copyWith({
    String? firstName,
    String? lastName,
    String? cin,
    String? city,
    String? district,
    String? Function()? photoUrl,
  }) => AppUser(
    uid: uid,
    role: role,
    name: firstName != null || lastName != null
        ? ProfileValidation.fullName(
            firstName ?? this.firstName,
            lastName ?? this.lastName,
          )
        : name,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    cin: cin ?? this.cin,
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

  static const partMax = 30;

  /// Prénom ou nom : 1 à 30 caractères.
  static bool isValidNamePart(String value) {
    final v = value.trim();
    return v.isNotEmpty && v.length <= partMax;
  }

  static String fullName(String first, String last) =>
      '${first.trim()} ${last.trim()}'.trim();

  /// CIN marocaine : 1 ou 2 lettres puis 3 à 6 chiffres (ex. BK123456).
  /// Les espaces sont retirés et les lettres mises en majuscules.
  static String normalizeCin(String value) =>
      value.replaceAll(RegExp(r'\s'), '').toUpperCase();

  static bool isValidCin(String value) =>
      RegExp(r'^[A-Z]{1,2}[0-9]{3,6}$').hasMatch(normalizeCin(value));
}
