// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Mâlem';

  @override
  String get tagline => 'Le bon artisan, au bon prix, près de chez vous.';

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get welcomeQuestion => 'Comment voulez-vous utiliser Mâlem ?';

  @override
  String get iAmClient => 'Je cherche un artisan';

  @override
  String get iAmClientHint => 'Publiez une demande et recevez des offres';

  @override
  String get iAmArtisan => 'Je suis artisan';

  @override
  String get iAmArtisanHint => 'Recevez des demandes près de vous';

  @override
  String get language => 'Langue';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get changeLanguage => 'Changer de langue';

  @override
  String get switchToArtisan => 'Passer en mode artisan';

  @override
  String get switchToClient => 'Passer en mode client';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get hello => 'Bonjour';

  @override
  String get whatDoYouNeed => 'De quoi avez-vous besoin ?';

  @override
  String get searchHint => 'Rechercher un service…';

  @override
  String get voiceSearch => 'Recherche vocale';

  @override
  String get urgentHelp => 'Dépannage urgent';

  @override
  String get urgentHelpSubtitle => 'Un artisan disponible maintenant';

  @override
  String get lastRequest => 'Dernière demande';

  @override
  String get noRequestYet => 'Vous n\'avez pas encore publié de demande.';

  @override
  String get tradePlumbing => 'Plomberie';

  @override
  String get tradeElectricity => 'Électricité';

  @override
  String get tradePainting => 'Peinture';

  @override
  String get tradeCarpentry => 'Menuiserie';

  @override
  String get tradeAirConditioning => 'Climatisation';

  @override
  String get tradeLocksmith => 'Serrurerie';

  @override
  String get nearbyRequests => 'Demandes à proximité';

  @override
  String get available => 'Disponible';

  @override
  String get offline => 'Hors ligne';

  @override
  String get todaySummary => 'Aujourd\'hui';

  @override
  String get todayEarnings => 'Gains';

  @override
  String get todayJobs => 'Interventions';

  @override
  String priceInDirhams(int amount) {
    return '$amount DH';
  }

  @override
  String get noNearbyRequests => 'Aucune demande pour l\'instant.';

  @override
  String get goOnlineHint =>
      'Passez en « Disponible » pour recevoir des demandes.';

  @override
  String get waitingRequestsHint => 'Les nouvelles demandes apparaîtront ici.';
}
