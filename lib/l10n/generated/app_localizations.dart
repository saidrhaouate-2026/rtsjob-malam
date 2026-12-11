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
  /// **'Hand'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In fr, this message translates to:
  /// **'Le bon artisan, au bon prix, près de chez vous.'**
  String get tagline;

  /// No description provided for @welcomeQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Comment voulez-vous utiliser Hand ?'**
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
  /// **'Votre besoin : fuite, prise, clim…'**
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

  /// No description provided for @phoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro de téléphone'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nous allons vous envoyer un code par SMS pour vérifier votre numéro.'**
  String get phoneSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de mobile'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'6 12 34 56 78'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un numéro de mobile marocain valide (06 ou 07).'**
  String get phoneInvalid;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé par SMS au {phone}'**
  String codeSentTo(String phone);

  /// No description provided for @codeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @changeNumber.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le numéro'**
  String get changeNumber;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est pas valide.'**
  String get errorInvalidPhone;

  /// No description provided for @errorInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Vérifiez et réessayez.'**
  String get errorInvalidCode;

  /// No description provided for @errorSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Le code a expiré. Demandez-en un nouveau.'**
  String get errorSessionExpired;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get errorTooManyRequests;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet.'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorUnknown;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil'**
  String get profileTitle;

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @nameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get nameLabel;

  /// No description provided for @nameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom (2 à 50 caractères).'**
  String get nameInvalid;

  /// No description provided for @phoneReadOnlyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneReadOnlyLabel;

  /// No description provided for @cityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityLabel;

  /// No description provided for @districtLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get districtLabel;

  /// No description provided for @districtHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : Malabata, Iberia, Beni Makada…'**
  String get districtHint;

  /// No description provided for @districtInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre quartier.'**
  String get districtInvalid;

  /// No description provided for @tradesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vos métiers'**
  String get tradesLabel;

  /// No description provided for @tradesInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un métier.'**
  String get tradesInvalid;

  /// No description provided for @artisanPendingNote.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte artisan sera vérifié par notre équipe avant de recevoir des demandes.'**
  String get artisanPendingNote;

  /// No description provided for @finishSignUp.
  ///
  /// In fr, this message translates to:
  /// **'Terminer l\'inscription'**
  String get finishSignUp;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré'**
  String get saved;

  /// No description provided for @saveError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer. Vérifiez votre connexion et réessayez.'**
  String get saveError;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @helloName.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String helloName(String name);

  /// No description provided for @newRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande'**
  String get newRequestTitle;

  /// No description provided for @tradeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Métier'**
  String get tradeLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : fuite sous l\'évier de la cuisine, l\'eau coule sans arrêt.'**
  String get descriptionHint;

  /// No description provided for @descriptionInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème (au moins 10 caractères).'**
  String get descriptionInvalid;

  /// No description provided for @addPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get addPhoto;

  /// No description provided for @addVoice.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get addVoice;

  /// No description provided for @mediaComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Photos et message vocal : bientôt disponibles.'**
  String get mediaComingSoon;

  /// No description provided for @addressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de l\'intervention'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In fr, this message translates to:
  /// **'Rue, numéro, quartier'**
  String get addressHint;

  /// No description provided for @addressInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez l\'adresse de l\'intervention.'**
  String get addressInvalid;

  /// No description provided for @useMyLocation.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position'**
  String get useMyLocation;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation (GPS) de votre téléphone.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez Hand à accéder à votre position dans les réglages du téléphone.'**
  String get locationPermissionDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Position introuvable. Tapez l\'adresse à la main.'**
  String get locationUnavailable;

  /// No description provided for @addressNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Adresse introuvable. Précisez-la ou utilisez votre position.'**
  String get addressNotFound;

  /// No description provided for @locationFound.
  ///
  /// In fr, this message translates to:
  /// **'Position trouvée'**
  String get locationFound;

  /// No description provided for @whenLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quand ?'**
  String get whenLabel;

  /// No description provided for @whenNow.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get whenNow;

  /// No description provided for @whenToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get whenToday;

  /// No description provided for @whenSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Planifier'**
  String get whenSchedule;

  /// No description provided for @scheduleInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date dans le futur (au moins 30 minutes).'**
  String get scheduleInvalid;

  /// No description provided for @priceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre prix (facultatif)'**
  String get priceLabel;

  /// No description provided for @priceHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : 150'**
  String get priceHint;

  /// No description provided for @priceInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un prix entre 10 et 100 000 DH.'**
  String get priceInvalid;

  /// No description provided for @priceNote.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour recevoir des propositions. Main-d\'œuvre uniquement, paiement en espèces ; les pièces sont à part.'**
  String get priceNote;

  /// No description provided for @currencyDh.
  ///
  /// In fr, this message translates to:
  /// **'DH'**
  String get currencyDh;

  /// No description provided for @sendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get sendRequest;

  /// No description provided for @requestSendError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer la demande. Vérifiez votre connexion et réessayez.'**
  String get requestSendError;

  /// No description provided for @requestSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande'**
  String get requestSentTitle;

  /// No description provided for @waitingOffers.
  ///
  /// In fr, this message translates to:
  /// **'En attente des offres des artisans…'**
  String get waitingOffers;

  /// No description provided for @offersOpenFor.
  ///
  /// In fr, this message translates to:
  /// **'Offres possibles encore {time}'**
  String offersOpenFor(String time);

  /// No description provided for @requestExpired.
  ///
  /// In fr, this message translates to:
  /// **'Délai terminé'**
  String get requestExpired;

  /// No description provided for @requestExpiredHint.
  ///
  /// In fr, this message translates to:
  /// **'Le délai de 30 minutes pour recevoir des offres est terminé.'**
  String get requestExpiredHint;

  /// No description provided for @offersAppearHere.
  ///
  /// In fr, this message translates to:
  /// **'Les offres des artisans s\'afficheront ici.'**
  String get offersAppearHere;

  /// No description provided for @cancelRequest.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get cancelRequest;

  /// No description provided for @cancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette demande ?'**
  String get cancelConfirm;

  /// No description provided for @cancelConfirmYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui, annuler'**
  String get cancelConfirmYes;

  /// No description provided for @keepRequest.
  ///
  /// In fr, this message translates to:
  /// **'Non, garder'**
  String get keepRequest;

  /// No description provided for @requestCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Demande annulée'**
  String get requestCancelled;

  /// No description provided for @noPriceProposed.
  ///
  /// In fr, this message translates to:
  /// **'Pas de prix proposé'**
  String get noPriceProposed;

  /// No description provided for @statusOpen.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'offres'**
  String get statusOpen;

  /// No description provided for @statusAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Artisan choisi'**
  String get statusAssigned;

  /// No description provided for @statusOnTheWay.
  ///
  /// In fr, this message translates to:
  /// **'En route'**
  String get statusOnTheWay;

  /// No description provided for @statusOnSite.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get statusOnSite;

  /// No description provided for @statusDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @requestNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Demande introuvable.'**
  String get requestNotFound;

  /// No description provided for @proposedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix proposé'**
  String get proposedPrice;

  /// No description provided for @accountPending.
  ///
  /// In fr, this message translates to:
  /// **'Compte en attente de validation'**
  String get accountPending;

  /// No description provided for @accountPendingHint.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie votre compte. Vous recevrez des demandes dès qu\'il sera validé.'**
  String get accountPendingHint;

  /// No description provided for @accountSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get accountSuspended;

  /// No description provided for @accountSuspendedHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte ne reçoit plus de demandes. Contactez l\'équipe Hand.'**
  String get accountSuspendedHint;

  /// No description provided for @distanceKm.
  ///
  /// In fr, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @timeLeft.
  ///
  /// In fr, this message translates to:
  /// **'Encore {time}'**
  String timeLeft(String time);

  /// No description provided for @acceptClientPrice.
  ///
  /// In fr, this message translates to:
  /// **'Accepter {price} DH'**
  String acceptClientPrice(int price);

  /// No description provided for @proposeMyPrice.
  ///
  /// In fr, this message translates to:
  /// **'Proposer mon prix'**
  String get proposeMyPrice;

  /// No description provided for @noClientPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'Pas de prix proposé : faites votre offre'**
  String get noClientPriceHint;

  /// No description provided for @myOfferSummary.
  ///
  /// In fr, this message translates to:
  /// **'Votre offre : {price} DH · {eta} min'**
  String myOfferSummary(int price, int eta);

  /// No description provided for @editMyOffer.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon offre'**
  String get editMyOffer;

  /// No description provided for @offerWithdrawnLabel.
  ///
  /// In fr, this message translates to:
  /// **'Offre retirée'**
  String get offerWithdrawnLabel;

  /// No description provided for @offerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Proposer mon prix'**
  String get offerTitle;

  /// No description provided for @yourPrice.
  ///
  /// In fr, this message translates to:
  /// **'Votre prix'**
  String get yourPrice;

  /// No description provided for @clientProposes.
  ///
  /// In fr, this message translates to:
  /// **'Le client propose {price} DH'**
  String clientProposes(int price);

  /// No description provided for @decreasePrice.
  ///
  /// In fr, this message translates to:
  /// **'Baisser de 10 DH'**
  String get decreasePrice;

  /// No description provided for @increasePrice.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter de 10 DH'**
  String get increasePrice;

  /// No description provided for @etaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Délai d\'arrivée'**
  String get etaLabel;

  /// No description provided for @etaMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String etaMinutes(int minutes);

  /// No description provided for @offerMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Message au client (facultatif)'**
  String get offerMessageLabel;

  /// No description provided for @offerMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : J\'ai les pièces, je peux venir tout de suite.'**
  String get offerMessageHint;

  /// No description provided for @sendOffer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer l\'offre'**
  String get sendOffer;

  /// No description provided for @updateOffer.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour l\'offre'**
  String get updateOffer;

  /// No description provided for @withdrawOffer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer mon offre'**
  String get withdrawOffer;

  /// No description provided for @offerSent.
  ///
  /// In fr, this message translates to:
  /// **'Offre envoyée au client'**
  String get offerSent;

  /// No description provided for @offerWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Offre retirée'**
  String get offerWithdrawn;

  /// No description provided for @offerError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer l\'offre. Vérifiez votre connexion et réessayez.'**
  String get offerError;

  /// No description provided for @requestNoLongerOpen.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'accepte plus d\'offres.'**
  String get requestNoLongerOpen;

  /// No description provided for @laborOnlyNote.
  ///
  /// In fr, this message translates to:
  /// **'Prix de la main-d\'œuvre, payé en espèces à la fin. Les pièces sont à part.'**
  String get laborOnlyNote;

  /// No description provided for @goingOnline.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de votre position…'**
  String get goingOnline;

  /// No description provided for @loadRequestsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les demandes.'**
  String get loadRequestsError;

  /// No description provided for @offersReceived.
  ///
  /// In fr, this message translates to:
  /// **'Offres reçues'**
  String get offersReceived;

  /// No description provided for @verifiedBadge.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié'**
  String get verifiedBadge;

  /// No description provided for @newArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newArtisan;

  /// No description provided for @ratingValue.
  ///
  /// In fr, this message translates to:
  /// **'{rating} ({count} avis)'**
  String ratingValue(String rating, int count);

  /// No description provided for @jobsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune intervention} =1{1 intervention} other{{count} interventions}}'**
  String jobsCount(int count);

  /// No description provided for @distanceAndEta.
  ///
  /// In fr, this message translates to:
  /// **'{km} km · arrive en {eta} min'**
  String distanceAndEta(String km, int eta);

  /// No description provided for @etaOnly.
  ///
  /// In fr, this message translates to:
  /// **'Arrive en {eta} min'**
  String etaOnly(int eta);

  /// No description provided for @acceptOffer.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptOffer;

  /// No description provided for @declineOffer.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get declineOffer;

  /// No description provided for @acceptConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accepter cette offre ?'**
  String get acceptConfirmTitle;

  /// No description provided for @acceptConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'{name} pour {price} DH. Les autres offres seront refusées.'**
  String acceptConfirmBody(String name, int price);

  /// No description provided for @acceptError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'accepter l\'offre. Réessayez.'**
  String get acceptError;

  /// No description provided for @offerDeclinedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Offre refusée'**
  String get offerDeclinedSnack;

  /// No description provided for @artisanChosenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Artisan choisi'**
  String get artisanChosenTitle;

  /// No description provided for @arrivesIn.
  ///
  /// In fr, this message translates to:
  /// **'Arrive dans environ {eta} min'**
  String arrivesIn(int eta);

  /// No description provided for @agreedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix convenu : {price} DH'**
  String agreedPrice(int price);

  /// No description provided for @startCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de début'**
  String get startCodeTitle;

  /// No description provided for @startCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Donnez ce code à l\'artisan quand il arrive : il le saisira pour commencer l\'intervention. Ne le donnez à personne d\'autre.'**
  String get startCodeHint;

  /// No description provided for @missionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Missions acceptées'**
  String get missionsTitle;

  /// No description provided for @missionAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Offre acceptée par le client'**
  String get missionAccepted;

  /// No description provided for @missionHint.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous à l\'adresse indiquée. Le client vous donnera le code de début.'**
  String get missionHint;

  /// No description provided for @trackingComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Le suivi détaillé (carte, étapes, appel) arrive à l\'étape suivante.'**
  String get trackingComingSoon;

  /// No description provided for @stepAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get stepAccepted;

  /// No description provided for @stepOnTheWay.
  ///
  /// In fr, this message translates to:
  /// **'En route'**
  String get stepOnTheWay;

  /// No description provided for @stepOnSite.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get stepOnSite;

  /// No description provided for @stepDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get stepDone;

  /// No description provided for @callButton.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callButton;

  /// No description provided for @whatsappButton.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get whatsappButton;

  /// No description provided for @cannotOpenLink.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir cette application sur ce téléphone.'**
  String get cannotOpenLink;

  /// No description provided for @priceDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détail du prix'**
  String get priceDetailTitle;

  /// No description provided for @laborLine.
  ///
  /// In fr, this message translates to:
  /// **'Main-d\'œuvre'**
  String get laborLine;

  /// No description provided for @partsLine.
  ///
  /// In fr, this message translates to:
  /// **'Pièces'**
  String get partsLine;

  /// No description provided for @partsExtra.
  ///
  /// In fr, this message translates to:
  /// **'à part, selon besoin'**
  String get partsExtra;

  /// No description provided for @cashLine.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en espèces à l\'artisan, à la fin.'**
  String get cashLine;

  /// No description provided for @missionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mission'**
  String get missionTitle;

  /// No description provided for @openMission.
  ///
  /// In fr, this message translates to:
  /// **'Voir la mission'**
  String get openMission;

  /// No description provided for @clientLabel.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get clientLabel;

  /// No description provided for @directionsButton.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get directionsButton;

  /// No description provided for @imOnTheWay.
  ///
  /// In fr, this message translates to:
  /// **'Je suis en route'**
  String get imOnTheWay;

  /// No description provided for @imArrived.
  ///
  /// In fr, this message translates to:
  /// **'Je suis arrivé : saisir le code'**
  String get imArrived;

  /// No description provided for @finishJob.
  ///
  /// In fr, this message translates to:
  /// **'Intervention terminée'**
  String get finishJob;

  /// No description provided for @enterCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de début'**
  String get enterCodeTitle;

  /// No description provided for @enterCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandez au client le code à 4 chiffres affiché sur son téléphone.'**
  String get enterCodeHint;

  /// No description provided for @wrongCode.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Vérifiez avec le client.'**
  String get wrongCode;

  /// No description provided for @confirmButton.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get confirmButton;

  /// No description provided for @finishConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'L\'intervention est terminée ?'**
  String get finishConfirmTitle;

  /// No description provided for @finishConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera invité à vous noter. Encaissez {price} DH en espèces (plus les pièces éventuelles).'**
  String finishConfirmBody(int price);

  /// No description provided for @statusOnTheWayClient.
  ///
  /// In fr, this message translates to:
  /// **'{name} est en route'**
  String statusOnTheWayClient(String name);

  /// No description provided for @statusOnSiteClient.
  ///
  /// In fr, this message translates to:
  /// **'{name} est sur place'**
  String statusOnSiteClient(String name);

  /// No description provided for @statusDoneClient.
  ///
  /// In fr, this message translates to:
  /// **'Intervention terminée'**
  String get statusDoneClient;

  /// No description provided for @rateArtisanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notez {name}'**
  String rateArtisanTitle(String name);

  /// No description provided for @rateClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notez le client'**
  String get rateClientTitle;

  /// No description provided for @rateCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Un commentaire ? (facultatif)'**
  String get rateCommentHint;

  /// No description provided for @sendReview.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la note'**
  String get sendReview;

  /// No description provided for @reviewThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre note !'**
  String get reviewThanks;

  /// No description provided for @reviewError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer la note. Réessayez.'**
  String get reviewError;

  /// No description provided for @starsLabel.
  ///
  /// In fr, this message translates to:
  /// **'{count} étoiles sur 5'**
  String starsLabel(int count);

  /// No description provided for @missionCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Le client a annulé cette demande.'**
  String get missionCancelled;

  /// No description provided for @doneTodayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get doneTodayLabel;

  /// No description provided for @adminMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode admin'**
  String get adminMode;

  /// No description provided for @adminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get adminTitle;

  /// No description provided for @tabArtisans.
  ///
  /// In fr, this message translates to:
  /// **'Artisans'**
  String get tabArtisans;

  /// No description provided for @tabRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get tabRequests;

  /// No description provided for @filterPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get filterPending;

  /// No description provided for @filterApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validés'**
  String get filterApproved;

  /// No description provided for @filterSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Suspendus'**
  String get filterSuspended;

  /// No description provided for @noArtisansHere.
  ///
  /// In fr, this message translates to:
  /// **'Aucun artisan dans cette liste.'**
  String get noArtisansHere;

  /// No description provided for @cinVerified.
  ///
  /// In fr, this message translates to:
  /// **'CIN vérifiée'**
  String get cinVerified;

  /// No description provided for @approveArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get approveArtisan;

  /// No description provided for @suspendArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Suspendre'**
  String get suspendArtisan;

  /// No description provided for @reactivateArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get reactivateArtisan;

  /// No description provided for @joinedOn.
  ///
  /// In fr, this message translates to:
  /// **'Inscrit le {date}'**
  String joinedOn(String date);

  /// No description provided for @last24h.
  ///
  /// In fr, this message translates to:
  /// **'Dernières 24 heures'**
  String get last24h;

  /// No description provided for @noRecentRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande ces dernières 24 heures.'**
  String get noRecentRequests;

  /// No description provided for @artisanApprovedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Artisan validé'**
  String get artisanApprovedSnack;

  /// No description provided for @artisanSuspendedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Artisan suspendu'**
  String get artisanSuspendedSnack;

  /// No description provided for @suspendConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suspendre {name} ?'**
  String suspendConfirmTitle(String name);

  /// No description provided for @suspendConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Il ne recevra plus de demandes jusqu\'à sa réactivation.'**
  String get suspendConfirmBody;

  /// No description provided for @approveNeedsCin.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez d\'abord la CIN de l\'artisan.'**
  String get approveNeedsCin;

  /// No description provided for @unknownName.
  ///
  /// In fr, this message translates to:
  /// **'(sans nom)'**
  String get unknownName;

  /// No description provided for @seeButton.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get seeButton;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get chooseFromGallery;

  /// No description provided for @removeMedia.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get removeMedia;

  /// No description provided for @recordVoice.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get recordVoice;

  /// No description provided for @recordingVoice.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement… {time}'**
  String recordingVoice(String time);

  /// No description provided for @stopRecording.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get stopRecording;

  /// No description provided for @voiceRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal ({time})'**
  String voiceRecorded(String time);

  /// No description provided for @playVoice.
  ///
  /// In fr, this message translates to:
  /// **'Écouter'**
  String get playVoice;

  /// No description provided for @pauseVoice.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pauseVoice;

  /// No description provided for @micDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez Hand à utiliser le micro dans les réglages du téléphone.'**
  String get micDenied;

  /// No description provided for @maxPhotosReached.
  ///
  /// In fr, this message translates to:
  /// **'3 photos maximum.'**
  String get maxPhotosReached;

  /// No description provided for @mediaHint.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à 3 photos et un message vocal de 60 secondes.'**
  String get mediaHint;

  /// No description provided for @mediaUploadError.
  ///
  /// In fr, this message translates to:
  /// **'La demande est envoyée, mais les photos ou le vocal n\'ont pas pu être joints.'**
  String get mediaUploadError;

  /// No description provided for @photosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get photosTitle;

  /// No description provided for @profileEarningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil et gains'**
  String get profileEarningsTitle;

  /// No description provided for @verificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifications'**
  String get verificationsTitle;

  /// No description provided for @phoneVerified.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone vérifié'**
  String get phoneVerified;

  /// No description provided for @cinVerifiedLabel.
  ///
  /// In fr, this message translates to:
  /// **'CIN vérifiée'**
  String get cinVerifiedLabel;

  /// No description provided for @cinPending.
  ///
  /// In fr, this message translates to:
  /// **'CIN en attente de vérification'**
  String get cinPending;

  /// No description provided for @accountApproved.
  ///
  /// In fr, this message translates to:
  /// **'Compte validé'**
  String get accountApproved;

  /// No description provided for @earningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes gains'**
  String get earningsTitle;

  /// No description provided for @thisWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois-ci'**
  String get thisMonth;

  /// No description provided for @totalJobs.
  ///
  /// In fr, this message translates to:
  /// **'Interventions'**
  String get totalJobs;

  /// No description provided for @averageRating.
  ///
  /// In fr, this message translates to:
  /// **'Note moyenne'**
  String get averageRating;

  /// No description provided for @noRatingYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis'**
  String get noRatingYet;

  /// No description provided for @aboutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Présentation'**
  String get aboutTitle;

  /// No description provided for @aboutEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-vous en quelques lignes : vos spécialités, votre expérience…'**
  String get aboutEmpty;

  /// No description provided for @yearsExperience.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Débutant} =1{1 an d\'expérience} other{{count} ans d\'expérience}}'**
  String yearsExperience(int count);

  /// No description provided for @editAbout.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la présentation'**
  String get editAbout;

  /// No description provided for @bioLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre présentation'**
  String get bioLabel;

  /// No description provided for @yearsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Années d\'expérience'**
  String get yearsLabel;

  /// No description provided for @portfolioTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes réalisations'**
  String get portfolioTitle;

  /// No description provided for @portfolioEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des photos de vos travaux : elles rassurent les clients.'**
  String get portfolioEmpty;

  /// No description provided for @addPortfolioPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get addPortfolioPhoto;

  /// No description provided for @portfolioMax.
  ///
  /// In fr, this message translates to:
  /// **'6 photos maximum.'**
  String get portfolioMax;

  /// No description provided for @reviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis des clients'**
  String get reviewsTitle;

  /// No description provided for @noReviewsYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour l\'instant.'**
  String get noReviewsYet;

  /// No description provided for @editMyInfo.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mes informations'**
  String get editMyInfo;

  /// No description provided for @jobsInPeriod.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune intervention} =1{1 intervention} other{{count} interventions}}'**
  String jobsInPeriod(int count);

  /// No description provided for @tradeMasonry.
  ///
  /// In fr, this message translates to:
  /// **'Maçonnerie'**
  String get tradeMasonry;

  /// No description provided for @tradeTiling.
  ///
  /// In fr, this message translates to:
  /// **'Carrelage'**
  String get tradeTiling;

  /// No description provided for @tradePlaster.
  ///
  /// In fr, this message translates to:
  /// **'Plâtre / Gebs'**
  String get tradePlaster;

  /// No description provided for @tradeAluminium.
  ///
  /// In fr, this message translates to:
  /// **'Aluminium et vitrerie'**
  String get tradeAluminium;

  /// No description provided for @tradeIronwork.
  ///
  /// In fr, this message translates to:
  /// **'Ferronnerie / Soudure'**
  String get tradeIronwork;

  /// No description provided for @tradeWaterproofing.
  ///
  /// In fr, this message translates to:
  /// **'Étanchéité'**
  String get tradeWaterproofing;

  /// No description provided for @tradeAppliances.
  ///
  /// In fr, this message translates to:
  /// **'Électroménager'**
  String get tradeAppliances;

  /// No description provided for @tradeGardening.
  ///
  /// In fr, this message translates to:
  /// **'Jardinage'**
  String get tradeGardening;

  /// No description provided for @tradeCleaning.
  ///
  /// In fr, this message translates to:
  /// **'Ménage'**
  String get tradeCleaning;

  /// No description provided for @tradeMoving.
  ///
  /// In fr, this message translates to:
  /// **'Déménagement'**
  String get tradeMoving;

  /// No description provided for @allTrades.
  ///
  /// In fr, this message translates to:
  /// **'Tous les métiers ({count})'**
  String allTrades(int count);

  /// No description provided for @allTradesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un métier'**
  String get allTradesTitle;

  /// No description provided for @myTrades.
  ///
  /// In fr, this message translates to:
  /// **'Mes métiers'**
  String get myTrades;

  /// No description provided for @cityInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre ville'**
  String get cityInvalid;

  /// No description provided for @profilePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil (facultative)'**
  String get profilePhoto;

  /// No description provided for @changePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la photo'**
  String get removePhoto;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil, vos photos et votre fiche artisan seront effacés définitivement. Vos demandes ouvertes seront annulées. Cette action est irréversible.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est en cours de suppression.'**
  String get deleteAccountDone;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @signUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription'**
  String get signUpTitle;

  /// No description provided for @welcomeClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get welcomeClientTitle;

  /// No description provided for @welcomeArtisanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Artisan'**
  String get welcomeArtisanTitle;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà un compte ?'**
  String get alreadyAccount;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @signUpAsClient.
  ///
  /// In fr, this message translates to:
  /// **'Inscription client'**
  String get signUpAsClient;

  /// No description provided for @signUpAsArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Inscription artisan'**
  String get signUpAsArtisan;

  /// No description provided for @firstNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastNameLabel;

  /// No description provided for @namePartInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez 1 à 30 caractères.'**
  String get namePartInvalid;

  /// No description provided for @themeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get themeLabel;

  /// No description provided for @themeAuto.
  ///
  /// In fr, this message translates to:
  /// **'Automatique'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @themeAutoHint.
  ///
  /// In fr, this message translates to:
  /// **'Clair en mode client, sombre en mode artisan.'**
  String get themeAutoHint;

  /// No description provided for @signInSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre numéro et votre mot de passe.'**
  String get signInSubtitle;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get passwordConfirmLabel;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères.'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe ne sont pas identiques.'**
  String get passwordMismatch;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @createPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre mot de passe'**
  String get createPasswordTitle;

  /// No description provided for @newPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordTitle;

  /// No description provided for @passwordExplain.
  ///
  /// In fr, this message translates to:
  /// **'Vous vous connecterez ensuite avec votre numéro et ce mot de passe, sans code SMS.'**
  String get passwordExplain;

  /// No description provided for @passwordSaved.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe enregistré.'**
  String get passwordSaved;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @errorWrongPassword.
  ///
  /// In fr, this message translates to:
  /// **'Numéro ou mot de passe incorrect.'**
  String get errorWrongPassword;

  /// No description provided for @errorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop simple. Choisissez-en un plus long.'**
  String get errorWeakPassword;

  /// No description provided for @errorRecentLogin.
  ///
  /// In fr, this message translates to:
  /// **'Pour votre sécurité, déconnectez-vous puis utilisez « Mot de passe oublié ».'**
  String get errorRecentLogin;

  /// No description provided for @resetPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Nous allons vérifier votre numéro par SMS, puis vous choisirez un nouveau mot de passe.'**
  String get resetPasswordHint;

  /// No description provided for @clientOnlyNotice.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro est déjà inscrit comme client : il ne peut pas devenir artisan. Pour proposer vos services, inscrivez-vous comme artisan avec un autre numéro.'**
  String get clientOnlyNotice;

  /// No description provided for @termsAcceptPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai lu et j\'accepte les '**
  String get termsAcceptPrefix;

  /// No description provided for @termsConditions.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsConditions;

  /// No description provided for @termsAnd.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get termsAnd;

  /// No description provided for @termsPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get termsPrivacy;

  /// No description provided for @termsDataConsent.
  ///
  /// In fr, this message translates to:
  /// **', y compris la conservation de mes données personnelles pour le fonctionnement du service.'**
  String get termsDataConsent;

  /// No description provided for @termsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez accepter les conditions pour continuer.'**
  String get termsRequired;

  /// No description provided for @termsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get termsTitle;

  /// No description provided for @termsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Pour continuer à utiliser Hand, merci de lire et d\'accepter nos Conditions d\'utilisation et notre Politique de confidentialité.'**
  String get termsIntro;

  /// No description provided for @termsAcceptButton.
  ///
  /// In fr, this message translates to:
  /// **'Accepter et continuer'**
  String get termsAcceptButton;

  /// No description provided for @relaunchRequest.
  ///
  /// In fr, this message translates to:
  /// **'Relancer ma demande'**
  String get relaunchRequest;

  /// No description provided for @relaunchesLeft.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Encore 1 relance possible} other{Encore {count} relances possibles}}'**
  String relaunchesLeft(int count);

  /// No description provided for @noMoreRelaunch.
  ///
  /// In fr, this message translates to:
  /// **'Plus de relance possible pour cette demande. Vous pouvez en publier une nouvelle.'**
  String get noMoreRelaunch;

  /// No description provided for @requestRelaunched.
  ///
  /// In fr, this message translates to:
  /// **'Demande relancée : les artisans proches sont prévenus.'**
  String get requestRelaunched;

  /// No description provided for @mapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Artisans autour de moi'**
  String get mapTitle;

  /// No description provided for @mapOpen.
  ///
  /// In fr, this message translates to:
  /// **'Voir les artisans autour de moi'**
  String get mapOpen;

  /// No description provided for @mapApprox.
  ///
  /// In fr, this message translates to:
  /// **'Positions approximatives (± 500 m) des artisans disponibles maintenant, à moins de 10 km.'**
  String get mapApprox;

  /// No description provided for @mapFallbackCenter.
  ///
  /// In fr, this message translates to:
  /// **'Position du téléphone non disponible : carte centrée sur Tanger.'**
  String get mapFallbackCenter;

  /// No description provided for @mapAllTrades.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get mapAllTrades;

  /// No description provided for @mapEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun artisan disponible près de vous pour le moment. Publiez votre demande : les artisans qui se connectent seront prévenus.'**
  String get mapEmpty;

  /// No description provided for @mapRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demander'**
  String get mapRequest;

  /// No description provided for @searchNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Je ne trouve pas : voir tous les métiers'**
  String get searchNoResult;

  /// No description provided for @searchNoResultHint.
  ///
  /// In fr, this message translates to:
  /// **'Publiez votre demande et choisissez le métier.'**
  String get searchNoResultHint;

  /// No description provided for @myRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get myRequestsTitle;

  /// No description provided for @myRequestsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez encore publié aucune demande.'**
  String get myRequestsEmpty;

  /// No description provided for @myJobsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes interventions'**
  String get myJobsTitle;

  /// No description provided for @myJobsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune intervention pour l\'instant. Acceptez une demande pour commencer.'**
  String get myJobsEmpty;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// No description provided for @moreOptions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get moreOptions;

  /// No description provided for @report.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get report;

  /// No description provided for @block.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get unblock;

  /// No description provided for @blockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer {name} ?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne verrez plus ses offres ou ses demandes, et il ne pourra plus vous faire d\'offre. Vous pourrez le débloquer depuis votre profil.'**
  String get blockBody;

  /// No description provided for @blockedDone.
  ///
  /// In fr, this message translates to:
  /// **'Personne bloquée.'**
  String get blockedDone;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi signalez-vous ?'**
  String get reportTitle;

  /// No description provided for @reportComment.
  ///
  /// In fr, this message translates to:
  /// **'Précisions (facultatif)'**
  String get reportComment;

  /// No description provided for @reportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In fr, this message translates to:
  /// **'Merci. L\'équipe Hand va examiner votre signalement.'**
  String get reportSent;

  /// No description provided for @reasonBehavior.
  ///
  /// In fr, this message translates to:
  /// **'Comportement inapproprié'**
  String get reasonBehavior;

  /// No description provided for @reasonFraud.
  ///
  /// In fr, this message translates to:
  /// **'Fraude ou arnaque'**
  String get reasonFraud;

  /// No description provided for @reasonOffensive.
  ///
  /// In fr, this message translates to:
  /// **'Contenu offensant (photo, texte, avis)'**
  String get reasonOffensive;

  /// No description provided for @reasonFake.
  ///
  /// In fr, this message translates to:
  /// **'Faux profil'**
  String get reasonFake;

  /// No description provided for @reasonNoShow.
  ///
  /// In fr, this message translates to:
  /// **'Ne s\'est pas présenté'**
  String get reasonNoShow;

  /// No description provided for @reasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reasonOther;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes bloquées'**
  String get blockedUsersTitle;

  /// No description provided for @blockedUsersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez bloqué personne.'**
  String get blockedUsersEmpty;

  /// No description provided for @tabReports.
  ///
  /// In fr, this message translates to:
  /// **'Signalements'**
  String get tabReports;

  /// No description provided for @reportsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun signalement à traiter.'**
  String get reportsEmpty;

  /// No description provided for @markResolved.
  ///
  /// In fr, this message translates to:
  /// **'Traité'**
  String get markResolved;

  /// No description provided for @reportedBy.
  ///
  /// In fr, this message translates to:
  /// **'Signalé par {uid}'**
  String reportedBy(String uid);

  /// No description provided for @clientOfRequest.
  ///
  /// In fr, this message translates to:
  /// **'Client ({trade})'**
  String clientOfRequest(String trade);

  /// No description provided for @reviewAuthor.
  ///
  /// In fr, this message translates to:
  /// **'Auteur de l\'avis'**
  String get reviewAuthor;

  /// No description provided for @sharingPosition.
  ///
  /// In fr, this message translates to:
  /// **'Votre position est partagée avec le client pendant le trajet (écran ouvert).'**
  String get sharingPosition;

  /// No description provided for @waitingArtisanPosition.
  ///
  /// In fr, this message translates to:
  /// **'En attente de la position de l\'artisan…'**
  String get waitingArtisanPosition;

  /// No description provided for @artisanDistance.
  ///
  /// In fr, this message translates to:
  /// **'L\'artisan est à {km} km'**
  String artisanDistance(String km);

  /// No description provided for @positionUpdated.
  ///
  /// In fr, this message translates to:
  /// **'{minutes, plural, =0{mis à jour à l\'instant} =1{mis à jour il y a 1 min} other{mis à jour il y a {minutes} min}}'**
  String positionUpdated(int minutes);

  /// No description provided for @inviteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inviter des amis'**
  String get inviteTitle;

  /// No description provided for @inviteClientHint.
  ///
  /// In fr, this message translates to:
  /// **'Partagez Hand par WhatsApp ou SMS'**
  String get inviteClientHint;

  /// No description provided for @inviteArtisanHint.
  ///
  /// In fr, this message translates to:
  /// **'Invitez d\'autres artisans à rejoindre Hand'**
  String get inviteArtisanHint;

  /// No description provided for @inviteSubject.
  ///
  /// In fr, this message translates to:
  /// **'Hand : le bon artisan, au bon prix'**
  String get inviteSubject;

  /// No description provided for @inviteMessageClient.
  ///
  /// In fr, this message translates to:
  /// **'Je t\'invite à essayer Hand : tu publies ton besoin (plombier, électricien, peintre…), les artisans proches te proposent leur prix et tu choisis. Télécharge l\'application ici : {link}'**
  String inviteMessageClient(String link);

  /// No description provided for @inviteMessageArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Tu es artisan ? Avec Hand, tu reçois des demandes de clients près de chez toi et tu proposes ton prix. Inscris-toi ici : {link}'**
  String inviteMessageArtisan(String link);

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTitle;

  /// No description provided for @modeClient.
  ///
  /// In fr, this message translates to:
  /// **'Mode client'**
  String get modeClient;

  /// No description provided for @modeArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Mode artisan'**
  String get modeArtisan;

  /// No description provided for @continueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueWithGoogle;

  /// No description provided for @googleHint.
  ///
  /// In fr, this message translates to:
  /// **'Avec le compte Gmail de votre téléphone : sans code SMS ni mot de passe.'**
  String get googleHint;

  /// No description provided for @orWithPhone.
  ///
  /// In fr, this message translates to:
  /// **'ou avec votre numéro'**
  String get orWithPhone;

  /// No description provided for @phoneForCallsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro de mobile'**
  String get phoneForCallsLabel;

  /// No description provided for @phoneForCallsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Il sert au client et à l\'artisan pour s\'appeler. Il ne pourra plus être changé ensuite.'**
  String get phoneForCallsHelp;

  /// No description provided for @typePrice.
  ///
  /// In fr, this message translates to:
  /// **'Saisir mon prix'**
  String get typePrice;

  /// No description provided for @typePriceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre prix (main-d\'œuvre)'**
  String get typePriceTitle;

  /// No description provided for @methodPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get methodPhone;

  /// No description provided for @methodGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get methodGoogle;

  /// No description provided for @orWord.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get orWord;

  /// No description provided for @feedbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get feedbackTitle;

  /// No description provided for @feedbackIntro.
  ///
  /// In fr, this message translates to:
  /// **'Un bug, quelque chose de difficile à comprendre, une idée ? Écrivez-nous : chaque remarque nous aide à améliorer Hand.'**
  String get feedbackIntro;

  /// No description provided for @feedbackBug.
  ///
  /// In fr, this message translates to:
  /// **'Problème'**
  String get feedbackBug;

  /// No description provided for @feedbackIdea.
  ///
  /// In fr, this message translates to:
  /// **'Idée'**
  String get feedbackIdea;

  /// No description provided for @feedbackOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get feedbackOther;

  /// No description provided for @feedbackMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre message'**
  String get feedbackMessageLabel;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : sur l\'écran des offres, le bouton Accepter ne marche pas.'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez en quelques mots (10 caractères minimum).'**
  String get feedbackTooShort;

  /// No description provided for @feedbackAddScreenshot.
  ///
  /// In fr, this message translates to:
  /// **'Joindre une capture d\'écran'**
  String get feedbackAddScreenshot;

  /// No description provided for @feedbackScreenshotAdded.
  ///
  /// In fr, this message translates to:
  /// **'Capture d\'écran jointe'**
  String get feedbackScreenshotAdded;

  /// No description provided for @feedbackScreenshotHelp.
  ///
  /// In fr, this message translates to:
  /// **'Astuce : faites une capture (boutons Marche + Volume bas), puis choisissez-la ici.'**
  String get feedbackScreenshotHelp;

  /// No description provided for @feedbackSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get feedbackSend;

  /// No description provided for @feedbackSent.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre message a bien été envoyé à l\'équipe Hand.'**
  String get feedbackSent;

  /// No description provided for @feedbackError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer le message. Vérifiez votre connexion et réessayez.'**
  String get feedbackError;

  /// No description provided for @tabFeedback.
  ///
  /// In fr, this message translates to:
  /// **'Retours'**
  String get tabFeedback;

  /// No description provided for @feedbackEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun retour à traiter.'**
  String get feedbackEmpty;

  /// No description provided for @feedbackSeeScreenshot.
  ///
  /// In fr, this message translates to:
  /// **'Voir la capture'**
  String get feedbackSeeScreenshot;

  /// No description provided for @introSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get introStart;

  /// No description provided for @intro1Title.
  ///
  /// In fr, this message translates to:
  /// **'Publiez votre besoin'**
  String get intro1Title;

  /// No description provided for @intro1Body.
  ///
  /// In fr, this message translates to:
  /// **'Plombier, électricien, peintre… Décrivez le problème avec une photo ou un message vocal, et proposez votre prix si vous voulez.'**
  String get intro1Body;

  /// No description provided for @intro2Title.
  ///
  /// In fr, this message translates to:
  /// **'Recevez des offres'**
  String get intro2Title;

  /// No description provided for @intro2Body.
  ///
  /// In fr, this message translates to:
  /// **'Les artisans proches vous répondent avec leur prix et leur délai. Comparez leurs notes et leurs interventions.'**
  String get intro2Body;

  /// No description provided for @intro3Title.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez et suivez'**
  String get intro3Title;

  /// No description provided for @intro3Body.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez l\'offre qui vous convient, suivez l\'artisan jusqu\'à chez vous, payez en espèces puis notez-le.'**
  String get intro3Body;

  /// No description provided for @tabStats.
  ///
  /// In fr, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @statsUsers.
  ///
  /// In fr, this message translates to:
  /// **'Inscrits'**
  String get statsUsers;

  /// No description provided for @statsRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes publiées'**
  String get statsRequests;

  /// No description provided for @statsJobs.
  ///
  /// In fr, this message translates to:
  /// **'Interventions'**
  String get statsJobs;

  /// No description provided for @statsArtisans.
  ///
  /// In fr, this message translates to:
  /// **'Artisans'**
  String get statsArtisans;

  /// No description provided for @statsToHandle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get statsToHandle;

  /// No description provided for @statsToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get statsToday;

  /// No description provided for @stats7Days.
  ///
  /// In fr, this message translates to:
  /// **'7 derniers jours'**
  String get stats7Days;

  /// No description provided for @statsTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get statsTotal;

  /// No description provided for @statsMatched.
  ///
  /// In fr, this message translates to:
  /// **'Artisan choisi'**
  String get statsMatched;

  /// No description provided for @statsDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get statsDone;

  /// No description provided for @statsOnline.
  ///
  /// In fr, this message translates to:
  /// **'Disponibles maintenant'**
  String get statsOnline;

  /// No description provided for @statsApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validés'**
  String get statsApproved;

  /// No description provided for @statsPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statsPending;

  /// No description provided for @statsPullHint.
  ///
  /// In fr, this message translates to:
  /// **'Tirez vers le bas pour mettre à jour.'**
  String get statsPullHint;

  /// No description provided for @statsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les statistiques.'**
  String get statsError;

  /// No description provided for @counterOfferButton.
  ///
  /// In fr, this message translates to:
  /// **'Proposer mon prix'**
  String get counterOfferButton;

  /// No description provided for @counterDialogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Proposer votre prix'**
  String get counterDialogTitle;

  /// No description provided for @counterDialogBody.
  ///
  /// In fr, this message translates to:
  /// **'{name} demande {price} DH. Proposez un prix plus bas : il pourra l\'accepter ou garder son prix.'**
  String counterDialogBody(String name, int price);

  /// No description provided for @counterLeft.
  ///
  /// In fr, this message translates to:
  /// **'Propositions restantes : {count}'**
  String counterLeft(int count);

  /// No description provided for @counterSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma proposition'**
  String get counterSend;

  /// No description provided for @counterSentSnack.
  ///
  /// In fr, this message translates to:
  /// **'Proposition envoyée à l\'artisan.'**
  String get counterSentSnack;

  /// No description provided for @counterPendingLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre proposition : {price} DH · en attente de la réponse de {name}'**
  String counterPendingLabel(int price, String name);

  /// No description provided for @counterAcceptedLabel.
  ///
  /// In fr, this message translates to:
  /// **'{name} a accepté votre prix.'**
  String counterAcceptedLabel(String name);

  /// No description provided for @counterDeclinedLabel.
  ///
  /// In fr, this message translates to:
  /// **'{name} garde son prix.'**
  String counterDeclinedLabel(String name);

  /// No description provided for @counterError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer la proposition. Réessayez.'**
  String get counterError;

  /// No description provided for @counterReceived.
  ///
  /// In fr, this message translates to:
  /// **'Le client propose {price} DH'**
  String counterReceived(int price);

  /// No description provided for @counterReceivedHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre offre : {price} DH. Acceptez son prix ou gardez le vôtre.'**
  String counterReceivedHint(int price);

  /// No description provided for @acceptCounter.
  ///
  /// In fr, this message translates to:
  /// **'Accepter {price} DH'**
  String acceptCounter(int price);

  /// No description provided for @keepMyPrice.
  ///
  /// In fr, this message translates to:
  /// **'Garder mon prix'**
  String get keepMyPrice;

  /// No description provided for @counterAcceptedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Prix accepté. Le client peut maintenant vous choisir.'**
  String get counterAcceptedSnack;

  /// No description provided for @counterKeptSnack.
  ///
  /// In fr, this message translates to:
  /// **'Vous gardez votre prix.'**
  String get counterKeptSnack;

  /// No description provided for @counterSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Un client propose un autre prix} other{{count} clients proposent un autre prix}}'**
  String counterSectionTitle(int count);

  /// No description provided for @otherRequestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autres demandes'**
  String get otherRequestsTitle;

  /// No description provided for @offerAlreadyDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Votre offre déjà refusée'**
  String get offerAlreadyDeclined;

  /// No description provided for @offerAlreadyWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez retiré votre offre : impossible d\'en envoyer une nouvelle pour cette demande.'**
  String get offerAlreadyWithdrawn;

  /// No description provided for @declinedOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offres refusées ({count})'**
  String declinedOffersTitle(int count);

  /// No description provided for @reconsiderOffer.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre cette offre'**
  String get reconsiderOffer;

  /// No description provided for @offerReconsideredSnack.
  ///
  /// In fr, this message translates to:
  /// **'Offre reprise : vous pouvez l\'accepter ou proposer votre prix.'**
  String get offerReconsideredSnack;

  /// No description provided for @artisanOnline.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get artisanOnline;

  /// No description provided for @artisanOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get artisanOffline;

  /// No description provided for @republishRequest.
  ///
  /// In fr, this message translates to:
  /// **'Republier la demande'**
  String get republishRequest;

  /// No description provided for @republishHint.
  ///
  /// In fr, this message translates to:
  /// **'Une nouvelle demande est préparée avec les mêmes informations. Ajoutez à nouveau vos photos ou votre vocal si besoin.'**
  String get republishHint;

  /// No description provided for @chatWithClient.
  ///
  /// In fr, this message translates to:
  /// **'Discussion avec le client'**
  String get chatWithClient;

  /// No description provided for @chatWithArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Discussion avec {name}'**
  String chatWithArtisan(String name);

  /// No description provided for @askClient.
  ///
  /// In fr, this message translates to:
  /// **'Poser une question au client'**
  String get askClient;

  /// No description provided for @messageArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get messageArtisan;

  /// No description provided for @chatHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un message…'**
  String get chatHint;

  /// No description provided for @chatEmptyArtisan.
  ///
  /// In fr, this message translates to:
  /// **'Besoin de précisions ? Posez vos questions au client : détails du problème, photos, accès…'**
  String get chatEmptyArtisan;

  /// No description provided for @chatEmptyClient.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message pour l\'instant.'**
  String get chatEmptyClient;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// No description provided for @chatAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer une photo'**
  String get chatAddPhoto;

  /// No description provided for @chatRecordVoice.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatRecordVoice;

  /// No description provided for @chatCancelVoice.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get chatCancelVoice;

  /// No description provided for @chatSendVoice.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le vocal'**
  String get chatSendVoice;

  /// No description provided for @chatPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatVoice.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get chatVoice;

  /// No description provided for @chatClosed.
  ///
  /// In fr, this message translates to:
  /// **'Discussion fermée : cette demande n\'est plus en cours.'**
  String get chatClosed;

  /// No description provided for @chatUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'est plus disponible.'**
  String get chatUnavailable;

  /// No description provided for @chatSendError.
  ///
  /// In fr, this message translates to:
  /// **'Message non envoyé. Vérifiez votre connexion.'**
  String get chatSendError;

  /// No description provided for @chatSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Questions des artisans'**
  String get chatSectionTitle;

  /// No description provided for @chatNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau message'**
  String get chatNew;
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
