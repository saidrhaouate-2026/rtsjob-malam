import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Mâlem'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In fr, this message translates to:
  /// **'Le bon artisan, au bon prix, près de chez vous.'**
  String get tagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcomeTitle;

  /// No description provided for @welcomeQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Comment voulez-vous utiliser Mâlem ?'**
  String get welcomeQuestion;

  /// No description provided for @iAmClient.
  ///
  /// In fr, this message translates to:
  /// **'Je cherche un artisan'**
  String get iAmClient;

  /// No description provided for @iAmClientHint.
  ///
  /// In fr, this message translates to:
  /// **'Publiez une demande et recevez des offres'**
  String get iAmClientHint;

  /// No description provided for @iAmArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Je suis artisan'**
  String get iAmArtisan;

  /// No description provided for @iAmArtisanHint.
  ///
  /// In fr, this message translates to:
  /// **'Recevez des demandes près de vous'**
  String get iAmArtisanHint;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @changeLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue'**
  String get changeLanguage;

  /// No description provided for @switchToArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Passer en mode artisan'**
  String get switchToArtisan;

  /// No description provided for @switchToClient.
  ///
  /// In fr, this message translates to:
  /// **'Passer en mode client'**
  String get switchToClient;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get comingSoon;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get hello;

  /// No description provided for @whatDoYouNeed.
  ///
  /// In fr, this message translates to:
  /// **'De quoi avez-vous besoin ?'**
  String get whatDoYouNeed;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un service…'**
  String get searchHint;

  /// No description provided for @voiceSearch.
  ///
  /// In fr, this message translates to:
  /// **'Recherche vocale'**
  String get voiceSearch;

  /// No description provided for @urgentHelp.
  ///
  /// In fr, this message translates to:
  /// **'Dépannage urgent'**
  String get urgentHelp;

  /// No description provided for @urgentHelpSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un artisan disponible maintenant'**
  String get urgentHelpSubtitle;

  /// No description provided for @lastRequest.
  ///
  /// In fr, this message translates to:
  /// **'Dernière demande'**
  String get lastRequest;

  /// No description provided for @noRequestYet.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas encore publié de demande.'**
  String get noRequestYet;

  /// No description provided for @tradePlumbing.
  ///
  /// In fr, this message translates to:
  /// **'Plomberie'**
  String get tradePlumbing;

  /// No description provided for @tradeElectricity.
  ///
  /// In fr, this message translates to:
  /// **'Électricité'**
  String get tradeElectricity;

  /// No description provided for @tradePainting.
  ///
  /// In fr, this message translates to:
  /// **'Peinture'**
  String get tradePainting;

  /// No description provided for @tradeCarpentry.
  ///
  /// In fr, this message translates to:
  /// **'Menuiserie'**
  String get tradeCarpentry;

  /// No description provided for @tradeAirConditioning.
  ///
  /// In fr, this message translates to:
  /// **'Climatisation'**
  String get tradeAirConditioning;

  /// No description provided for @tradeLocksmith.
  ///
  /// In fr, this message translates to:
  /// **'Serrurerie'**
  String get tradeLocksmith;

  /// No description provided for @nearbyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes à proximité'**
  String get nearbyRequests;

  /// No description provided for @available.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get available;

  /// No description provided for @offline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get offline;

  /// No description provided for @todaySummary.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get todaySummary;

  /// No description provided for @todayEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Gains'**
  String get todayEarnings;

  /// No description provided for @todayJobs.
  ///
  /// In fr, this message translates to:
  /// **'Interventions'**
  String get todayJobs;

  /// No description provided for @priceInDirhams.
  ///
  /// In fr, this message translates to:
  /// **'{amount} DH'**
  String priceInDirhams(int amount);

  /// No description provided for @noNearbyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande pour l\'instant.'**
  String get noNearbyRequests;

  /// No description provided for @goOnlineHint.
  ///
  /// In fr, this message translates to:
  /// **'Passez en « Disponible » pour recevoir des demandes.'**
  String get goOnlineHint;

  /// No description provided for @waitingRequestsHint.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles demandes apparaîtront ici.'**
  String get waitingRequestsHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
