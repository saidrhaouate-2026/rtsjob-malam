// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Hand';

  @override
  String get tagline => 'Le bon artisan, au bon prix, près de chez vous.';

  @override
  String get welcomeQuestion => 'Comment voulez-vous utiliser Hand ?';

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
  String get searchHint => 'Votre besoin : fuite, prise, clim…';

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

  @override
  String get phoneTitle => 'Votre numéro de téléphone';

  @override
  String get phoneSubtitle =>
      'Nous allons vous envoyer un code par SMS pour vérifier votre numéro.';

  @override
  String get phoneLabel => 'Numéro de mobile';

  @override
  String get phoneHint => '6 12 34 56 78';

  @override
  String get phoneInvalid =>
      'Entrez un numéro de mobile marocain valide (06 ou 07).';

  @override
  String get sendCode => 'Recevoir le code';

  @override
  String get codeTitle => 'Entrez le code';

  @override
  String codeSentTo(String phone) {
    return 'Code envoyé par SMS au $phone';
  }

  @override
  String get codeLabel => 'Code à 6 chiffres';

  @override
  String get verify => 'Valider';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String resendIn(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get changeNumber => 'Modifier le numéro';

  @override
  String get errorInvalidPhone => 'Ce numéro n\'est pas valide.';

  @override
  String get errorInvalidCode => 'Code incorrect. Vérifiez et réessayez.';

  @override
  String get errorSessionExpired => 'Le code a expiré. Demandez-en un nouveau.';

  @override
  String get errorTooManyRequests =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get errorNetwork => 'Pas de connexion internet.';

  @override
  String get errorUnknown => 'Une erreur est survenue. Réessayez.';

  @override
  String get profileTitle => 'Votre profil';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get nameLabel => 'Nom complet';

  @override
  String get nameInvalid => 'Entrez votre nom (2 à 50 caractères).';

  @override
  String get phoneReadOnlyLabel => 'Téléphone';

  @override
  String get cityLabel => 'Ville';

  @override
  String get districtLabel => 'Quartier';

  @override
  String get districtHint => 'Ex. : Malabata, Iberia, Beni Makada…';

  @override
  String get districtInvalid => 'Entrez votre quartier.';

  @override
  String get tradesLabel => 'Vos métiers';

  @override
  String get tradesInvalid => 'Choisissez au moins un métier.';

  @override
  String get artisanPendingNote =>
      'Votre compte artisan sera vérifié par notre équipe avant de recevoir des demandes.';

  @override
  String get finishSignUp => 'Terminer l\'inscription';

  @override
  String get save => 'Enregistrer';

  @override
  String get saved => 'Profil enregistré';

  @override
  String get saveError =>
      'Impossible d\'enregistrer. Vérifiez votre connexion et réessayez.';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String helloName(String name) {
    return 'Bonjour $name';
  }

  @override
  String get newRequestTitle => 'Nouvelle demande';

  @override
  String get tradeLabel => 'Métier';

  @override
  String get descriptionLabel => 'Décrivez le problème';

  @override
  String get descriptionHint =>
      'Ex. : fuite sous l\'évier de la cuisine, l\'eau coule sans arrêt.';

  @override
  String get descriptionInvalid =>
      'Décrivez le problème (au moins 10 caractères).';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get addVoice => 'Message vocal';

  @override
  String get mediaComingSoon =>
      'Photos et message vocal : bientôt disponibles.';

  @override
  String get addressLabel => 'Adresse de l\'intervention';

  @override
  String get addressHint => 'Rue, numéro, quartier';

  @override
  String get addressInvalid => 'Entrez l\'adresse de l\'intervention.';

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get locationServiceDisabled =>
      'Activez la localisation (GPS) de votre téléphone.';

  @override
  String get locationPermissionDenied =>
      'Autorisez Hand à accéder à votre position dans les réglages du téléphone.';

  @override
  String get locationUnavailable =>
      'Position introuvable. Tapez l\'adresse à la main.';

  @override
  String get addressNotFound =>
      'Adresse introuvable. Précisez-la ou utilisez votre position.';

  @override
  String get locationFound => 'Position trouvée';

  @override
  String get whenLabel => 'Quand ?';

  @override
  String get whenNow => 'Maintenant';

  @override
  String get whenToday => 'Aujourd\'hui';

  @override
  String get whenSchedule => 'Planifier';

  @override
  String get scheduleInvalid =>
      'Choisissez une date dans le futur (au moins 30 minutes).';

  @override
  String get priceLabel => 'Votre prix (facultatif)';

  @override
  String get priceHint => 'Ex. : 150';

  @override
  String get priceInvalid => 'Entrez un prix entre 10 et 100 000 DH.';

  @override
  String get priceNote =>
      'Laissez vide pour recevoir des propositions. Main-d\'œuvre uniquement, paiement en espèces ; les pièces sont à part.';

  @override
  String get currencyDh => 'DH';

  @override
  String get sendRequest => 'Envoyer la demande';

  @override
  String get requestSendError =>
      'Impossible d\'envoyer la demande. Vérifiez votre connexion et réessayez.';

  @override
  String get requestSentTitle => 'Votre demande';

  @override
  String get waitingOffers => 'En attente des offres des artisans…';

  @override
  String offersOpenFor(String time) {
    return 'Offres possibles encore $time';
  }

  @override
  String get requestExpired => 'Délai terminé';

  @override
  String get requestExpiredHint =>
      'Le délai de 30 minutes pour recevoir des offres est terminé.';

  @override
  String get offersAppearHere => 'Les offres des artisans s\'afficheront ici.';

  @override
  String get cancelRequest => 'Annuler la demande';

  @override
  String get cancelConfirm => 'Annuler cette demande ?';

  @override
  String get cancelConfirmYes => 'Oui, annuler';

  @override
  String get keepRequest => 'Non, garder';

  @override
  String get requestCancelled => 'Demande annulée';

  @override
  String get noPriceProposed => 'Pas de prix proposé';

  @override
  String get statusOpen => 'En attente d\'offres';

  @override
  String get statusAssigned => 'Artisan choisi';

  @override
  String get statusOnTheWay => 'En route';

  @override
  String get statusOnSite => 'Sur place';

  @override
  String get statusDone => 'Terminée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get requestNotFound => 'Demande introuvable.';

  @override
  String get proposedPrice => 'Prix proposé';

  @override
  String get accountPending => 'Compte en attente de validation';

  @override
  String get accountPendingHint =>
      'Notre équipe vérifie votre compte. Vous recevrez des demandes dès qu\'il sera validé.';

  @override
  String get accountSuspended => 'Compte suspendu';

  @override
  String get accountSuspendedHint =>
      'Votre compte ne reçoit plus de demandes. Contactez l\'équipe Hand.';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String timeLeft(String time) {
    return 'Encore $time';
  }

  @override
  String acceptClientPrice(int price) {
    return 'Accepter $price DH';
  }

  @override
  String get proposeMyPrice => 'Proposer mon prix';

  @override
  String get noClientPriceHint => 'Pas de prix proposé : faites votre offre';

  @override
  String myOfferSummary(int price, int eta) {
    return 'Votre offre : $price DH · $eta min';
  }

  @override
  String get editMyOffer => 'Modifier mon offre';

  @override
  String get offerWithdrawnLabel => 'Offre retirée';

  @override
  String get offerTitle => 'Proposer mon prix';

  @override
  String get yourPrice => 'Votre prix';

  @override
  String clientProposes(int price) {
    return 'Le client propose $price DH';
  }

  @override
  String get decreasePrice => 'Baisser de 10 DH';

  @override
  String get increasePrice => 'Augmenter de 10 DH';

  @override
  String get etaLabel => 'Délai d\'arrivée';

  @override
  String etaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get offerMessageLabel => 'Message au client (facultatif)';

  @override
  String get offerMessageHint =>
      'Ex. : J\'ai les pièces, je peux venir tout de suite.';

  @override
  String get sendOffer => 'Envoyer l\'offre';

  @override
  String get updateOffer => 'Mettre à jour l\'offre';

  @override
  String get withdrawOffer => 'Retirer mon offre';

  @override
  String get offerSent => 'Offre envoyée au client';

  @override
  String get offerWithdrawn => 'Offre retirée';

  @override
  String get offerError =>
      'Impossible d\'envoyer l\'offre. Vérifiez votre connexion et réessayez.';

  @override
  String get requestNoLongerOpen => 'Cette demande n\'accepte plus d\'offres.';

  @override
  String get laborOnlyNote =>
      'Prix de la main-d\'œuvre, payé en espèces à la fin. Les pièces sont à part.';

  @override
  String get goingOnline => 'Recherche de votre position…';

  @override
  String get loadRequestsError => 'Impossible de charger les demandes.';

  @override
  String get offersReceived => 'Offres reçues';

  @override
  String get verifiedBadge => 'Vérifié';

  @override
  String get newArtisan => 'Nouveau';

  @override
  String ratingValue(String rating, int count) {
    return '$rating ($count avis)';
  }

  @override
  String jobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interventions',
      one: '1 intervention',
      zero: 'Aucune intervention',
    );
    return '$_temp0';
  }

  @override
  String distanceAndEta(String km, int eta) {
    return '$km km · arrive en $eta min';
  }

  @override
  String etaOnly(int eta) {
    return 'Arrive en $eta min';
  }

  @override
  String get acceptOffer => 'Accepter';

  @override
  String get declineOffer => 'Refuser';

  @override
  String get acceptConfirmTitle => 'Accepter cette offre ?';

  @override
  String acceptConfirmBody(String name, int price) {
    return '$name pour $price DH. Les autres offres seront refusées.';
  }

  @override
  String get acceptError => 'Impossible d\'accepter l\'offre. Réessayez.';

  @override
  String get offerDeclinedSnack => 'Offre refusée';

  @override
  String get artisanChosenTitle => 'Artisan choisi';

  @override
  String arrivesIn(int eta) {
    return 'Arrive dans environ $eta min';
  }

  @override
  String agreedPrice(int price) {
    return 'Prix convenu : $price DH';
  }

  @override
  String get startCodeTitle => 'Code de début';

  @override
  String get startCodeHint =>
      'Donnez ce code à l\'artisan quand il arrive : il le saisira pour commencer l\'intervention. Ne le donnez à personne d\'autre.';

  @override
  String get missionsTitle => 'Missions acceptées';

  @override
  String get missionAccepted => 'Offre acceptée par le client';

  @override
  String get missionHint =>
      'Rendez-vous à l\'adresse indiquée. Le client vous donnera le code de début.';

  @override
  String get trackingComingSoon =>
      'Le suivi détaillé (carte, étapes, appel) arrive à l\'étape suivante.';

  @override
  String get stepAccepted => 'Acceptée';

  @override
  String get stepOnTheWay => 'En route';

  @override
  String get stepOnSite => 'Sur place';

  @override
  String get stepDone => 'Terminée';

  @override
  String get callButton => 'Appeler';

  @override
  String get whatsappButton => 'WhatsApp';

  @override
  String get cannotOpenLink =>
      'Impossible d\'ouvrir cette application sur ce téléphone.';

  @override
  String get priceDetailTitle => 'Détail du prix';

  @override
  String get laborLine => 'Main-d\'œuvre';

  @override
  String get partsLine => 'Pièces';

  @override
  String get partsExtra => 'à part, selon besoin';

  @override
  String get cashLine => 'Paiement en espèces à l\'artisan, à la fin.';

  @override
  String get missionTitle => 'Mission';

  @override
  String get openMission => 'Voir la mission';

  @override
  String get clientLabel => 'Client';

  @override
  String get directionsButton => 'Itinéraire';

  @override
  String get imOnTheWay => 'Je suis en route';

  @override
  String get imArrived => 'Je suis arrivé : saisir le code';

  @override
  String get finishJob => 'Intervention terminée';

  @override
  String get enterCodeTitle => 'Code de début';

  @override
  String get enterCodeHint =>
      'Demandez au client le code à 4 chiffres affiché sur son téléphone.';

  @override
  String get wrongCode => 'Code incorrect. Vérifiez avec le client.';

  @override
  String get confirmButton => 'Valider';

  @override
  String get finishConfirmTitle => 'L\'intervention est terminée ?';

  @override
  String finishConfirmBody(int price) {
    return 'Le client sera invité à vous noter. Encaissez $price DH en espèces (plus les pièces éventuelles).';
  }

  @override
  String statusOnTheWayClient(String name) {
    return '$name est en route';
  }

  @override
  String statusOnSiteClient(String name) {
    return '$name est sur place';
  }

  @override
  String get statusDoneClient => 'Intervention terminée';

  @override
  String rateArtisanTitle(String name) {
    return 'Notez $name';
  }

  @override
  String get rateClientTitle => 'Notez le client';

  @override
  String get rateCommentHint => 'Un commentaire ? (facultatif)';

  @override
  String get sendReview => 'Envoyer la note';

  @override
  String get reviewThanks => 'Merci pour votre note !';

  @override
  String get reviewError => 'Impossible d\'envoyer la note. Réessayez.';

  @override
  String starsLabel(int count) {
    return '$count étoiles sur 5';
  }

  @override
  String get missionCancelled => 'Le client a annulé cette demande.';

  @override
  String get doneTodayLabel => 'Terminée';

  @override
  String get adminMode => 'Mode admin';

  @override
  String get adminTitle => 'Administration';

  @override
  String get tabArtisans => 'Artisans';

  @override
  String get tabRequests => 'Demandes';

  @override
  String get filterPending => 'En attente';

  @override
  String get filterApproved => 'Validés';

  @override
  String get filterSuspended => 'Suspendus';

  @override
  String get noArtisansHere => 'Aucun artisan dans cette liste.';

  @override
  String get cinVerified => 'CIN vérifiée';

  @override
  String get approveArtisan => 'Valider';

  @override
  String get suspendArtisan => 'Suspendre';

  @override
  String get reactivateArtisan => 'Réactiver';

  @override
  String joinedOn(String date) {
    return 'Inscrit le $date';
  }

  @override
  String get last24h => 'Dernières 24 heures';

  @override
  String get noRecentRequests => 'Aucune demande ces dernières 24 heures.';

  @override
  String get artisanApprovedSnack => 'Artisan validé';

  @override
  String get artisanSuspendedSnack => 'Artisan suspendu';

  @override
  String suspendConfirmTitle(String name) {
    return 'Suspendre $name ?';
  }

  @override
  String get suspendConfirmBody =>
      'Il ne recevra plus de demandes jusqu\'à sa réactivation.';

  @override
  String get approveNeedsCin => 'Vérifiez d\'abord la CIN de l\'artisan.';

  @override
  String get unknownName => '(sans nom)';

  @override
  String get seeButton => 'Voir';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get removeMedia => 'Supprimer';

  @override
  String get recordVoice => 'Message vocal';

  @override
  String recordingVoice(String time) {
    return 'Enregistrement… $time';
  }

  @override
  String get stopRecording => 'Arrêter';

  @override
  String voiceRecorded(String time) {
    return 'Message vocal ($time)';
  }

  @override
  String get playVoice => 'Écouter';

  @override
  String get pauseVoice => 'Pause';

  @override
  String get micDenied =>
      'Autorisez Hand à utiliser le micro dans les réglages du téléphone.';

  @override
  String get maxPhotosReached => '3 photos maximum.';

  @override
  String get mediaHint =>
      'Jusqu\'à 3 photos et un message vocal de 60 secondes.';

  @override
  String get mediaUploadError =>
      'La demande est envoyée, mais les photos ou le vocal n\'ont pas pu être joints.';

  @override
  String get photosTitle => 'Photos';

  @override
  String get profileEarningsTitle => 'Profil et gains';

  @override
  String get verificationsTitle => 'Vérifications';

  @override
  String get phoneVerified => 'Téléphone vérifié';

  @override
  String get cinVerifiedLabel => 'CIN vérifiée';

  @override
  String get cinPending => 'CIN en attente de vérification';

  @override
  String get accountApproved => 'Compte validé';

  @override
  String get earningsTitle => 'Mes gains';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get thisMonth => 'Ce mois-ci';

  @override
  String get totalJobs => 'Interventions';

  @override
  String get averageRating => 'Note moyenne';

  @override
  String get noRatingYet => 'Pas encore d\'avis';

  @override
  String get aboutTitle => 'Présentation';

  @override
  String get aboutEmpty =>
      'Présentez-vous en quelques lignes : vos spécialités, votre expérience…';

  @override
  String yearsExperience(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans d\'expérience',
      one: '1 an d\'expérience',
      zero: 'Débutant',
    );
    return '$_temp0';
  }

  @override
  String get editAbout => 'Modifier la présentation';

  @override
  String get bioLabel => 'Votre présentation';

  @override
  String get yearsLabel => 'Années d\'expérience';

  @override
  String get portfolioTitle => 'Mes réalisations';

  @override
  String get portfolioEmpty =>
      'Ajoutez des photos de vos travaux : elles rassurent les clients.';

  @override
  String get addPortfolioPhoto => 'Ajouter une photo';

  @override
  String get portfolioMax => '6 photos maximum.';

  @override
  String get reviewsTitle => 'Avis des clients';

  @override
  String get noReviewsYet => 'Aucun avis pour l\'instant.';

  @override
  String get editMyInfo => 'Modifier mes informations';

  @override
  String jobsInPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interventions',
      one: '1 intervention',
      zero: 'aucune intervention',
    );
    return '$_temp0';
  }

  @override
  String get tradeMasonry => 'Maçonnerie';

  @override
  String get tradeTiling => 'Carrelage';

  @override
  String get tradePlaster => 'Plâtre / Gebs';

  @override
  String get tradeAluminium => 'Aluminium et vitrerie';

  @override
  String get tradeIronwork => 'Ferronnerie / Soudure';

  @override
  String get tradeWaterproofing => 'Étanchéité';

  @override
  String get tradeAppliances => 'Électroménager';

  @override
  String get tradeGardening => 'Jardinage';

  @override
  String get tradeCleaning => 'Ménage';

  @override
  String get tradeMoving => 'Déménagement';

  @override
  String allTrades(int count) {
    return 'Tous les métiers ($count)';
  }

  @override
  String get allTradesTitle => 'Choisissez un métier';

  @override
  String get myTrades => 'Mes métiers';

  @override
  String get cityInvalid => 'Choisissez votre ville';

  @override
  String get profilePhoto => 'Photo de profil (facultative)';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountBody =>
      'Votre profil, vos photos et votre fiche artisan seront effacés définitivement. Vos demandes ouvertes seront annulées. Cette action est irréversible.';

  @override
  String get deleteAccountConfirm => 'Supprimer définitivement';

  @override
  String get deleteAccountDone => 'Votre compte est en cours de suppression.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get signUpTitle => 'Inscription';

  @override
  String get welcomeClientTitle => 'Client';

  @override
  String get welcomeArtisanTitle => 'Artisan';

  @override
  String get alreadyAccount => 'Vous avez déjà un compte ?';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUpAsClient => 'Inscription client';

  @override
  String get signUpAsArtisan => 'Inscription artisan';

  @override
  String get firstNameLabel => 'Prénom';

  @override
  String get lastNameLabel => 'Nom';

  @override
  String get namePartInvalid => 'Entrez 1 à 30 caractères.';

  @override
  String get themeLabel => 'Thème';

  @override
  String get themeAuto => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeAutoHint => 'Clair en mode client, sombre en mode artisan.';

  @override
  String get signInSubtitle => 'Entrez votre numéro et votre mot de passe.';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordConfirmLabel => 'Confirmer le mot de passe';

  @override
  String get passwordTooShort => 'Au moins 8 caractères.';

  @override
  String get passwordMismatch =>
      'Les deux mots de passe ne sont pas identiques.';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get createPasswordTitle => 'Créez votre mot de passe';

  @override
  String get newPasswordTitle => 'Nouveau mot de passe';

  @override
  String get passwordExplain =>
      'Vous vous connecterez ensuite avec votre numéro et ce mot de passe, sans code SMS.';

  @override
  String get passwordSaved => 'Mot de passe enregistré.';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get errorWrongPassword => 'Numéro ou mot de passe incorrect.';

  @override
  String get errorWeakPassword =>
      'Mot de passe trop simple. Choisissez-en un plus long.';

  @override
  String get errorRecentLogin =>
      'Pour votre sécurité, déconnectez-vous puis utilisez « Mot de passe oublié ».';

  @override
  String get resetPasswordHint =>
      'Nous allons vérifier votre numéro par SMS, puis vous choisirez un nouveau mot de passe.';

  @override
  String get clientOnlyNotice =>
      'Ce numéro est déjà inscrit comme client : il ne peut pas devenir artisan. Pour proposer vos services, inscrivez-vous comme artisan avec un autre numéro.';

  @override
  String get termsAcceptPrefix => 'J\'ai lu et j\'accepte les ';

  @override
  String get termsConditions => 'Conditions d\'utilisation';

  @override
  String get termsAnd => ' et la ';

  @override
  String get termsPrivacy => 'Politique de confidentialité';

  @override
  String get termsDataConsent =>
      ', y compris la conservation de mes données personnelles pour le fonctionnement du service.';

  @override
  String get termsRequired =>
      'Vous devez accepter les conditions pour continuer.';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get termsIntro =>
      'Pour continuer à utiliser Hand, merci de lire et d\'accepter nos Conditions d\'utilisation et notre Politique de confidentialité.';

  @override
  String get termsAcceptButton => 'Accepter et continuer';

  @override
  String get relaunchRequest => 'Relancer ma demande';

  @override
  String relaunchesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count relances possibles',
      one: 'Encore 1 relance possible',
    );
    return '$_temp0';
  }

  @override
  String get noMoreRelaunch =>
      'Plus de relance possible pour cette demande. Vous pouvez en publier une nouvelle.';

  @override
  String get requestRelaunched =>
      'Demande relancée : les artisans proches sont prévenus.';

  @override
  String get mapTitle => 'Artisans autour de moi';

  @override
  String get mapOpen => 'Voir les artisans autour de moi';

  @override
  String get mapApprox =>
      'Positions approximatives (± 500 m) des artisans disponibles maintenant, à moins de 10 km.';

  @override
  String get mapFallbackCenter =>
      'Position du téléphone non disponible : carte centrée sur Tanger.';

  @override
  String get mapAllTrades => 'Tous';

  @override
  String get mapEmpty =>
      'Aucun artisan disponible près de vous pour le moment. Publiez votre demande : les artisans qui se connectent seront prévenus.';

  @override
  String get mapRequest => 'Demander';

  @override
  String get searchNoResult => 'Je ne trouve pas : voir tous les métiers';

  @override
  String get searchNoResultHint =>
      'Publiez votre demande et choisissez le métier.';

  @override
  String get myRequestsTitle => 'Mes demandes';

  @override
  String get myRequestsEmpty => 'Vous n\'avez encore publié aucune demande.';

  @override
  String get myJobsTitle => 'Mes interventions';

  @override
  String get myJobsEmpty =>
      'Aucune intervention pour l\'instant. Acceptez une demande pour commencer.';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get report => 'Signaler';

  @override
  String get block => 'Bloquer';

  @override
  String get unblock => 'Débloquer';

  @override
  String blockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get blockBody =>
      'Vous ne verrez plus ses offres ou ses demandes, et il ne pourra plus vous faire d\'offre. Vous pourrez le débloquer depuis votre profil.';

  @override
  String get blockedDone => 'Personne bloquée.';

  @override
  String get reportTitle => 'Pourquoi signalez-vous ?';

  @override
  String get reportComment => 'Précisions (facultatif)';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSent =>
      'Merci. L\'équipe Hand va examiner votre signalement.';

  @override
  String get reasonBehavior => 'Comportement inapproprié';

  @override
  String get reasonFraud => 'Fraude ou arnaque';

  @override
  String get reasonOffensive => 'Contenu offensant (photo, texte, avis)';

  @override
  String get reasonFake => 'Faux profil';

  @override
  String get reasonNoShow => 'Ne s\'est pas présenté';

  @override
  String get reasonOther => 'Autre';

  @override
  String get blockedUsersTitle => 'Personnes bloquées';

  @override
  String get blockedUsersEmpty => 'Vous n\'avez bloqué personne.';

  @override
  String get tabReports => 'Signalements';

  @override
  String get reportsEmpty => 'Aucun signalement à traiter.';

  @override
  String get markResolved => 'Traité';

  @override
  String reportedBy(String uid) {
    return 'Signalé par $uid';
  }

  @override
  String clientOfRequest(String trade) {
    return 'Client ($trade)';
  }

  @override
  String get reviewAuthor => 'Auteur de l\'avis';

  @override
  String get sharingPosition =>
      'Votre position est partagée avec le client pendant le trajet (écran ouvert).';

  @override
  String get waitingArtisanPosition =>
      'En attente de la position de l\'artisan…';

  @override
  String artisanDistance(String km) {
    return 'L\'artisan est à $km km';
  }

  @override
  String positionUpdated(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'mis à jour il y a $minutes min',
      one: 'mis à jour il y a 1 min',
      zero: 'mis à jour à l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get inviteTitle => 'Inviter des amis';

  @override
  String get inviteClientHint => 'Partagez Hand par WhatsApp ou SMS';

  @override
  String get inviteArtisanHint => 'Invitez d\'autres artisans à rejoindre Hand';

  @override
  String get inviteSubject => 'Hand : le bon artisan, au bon prix';

  @override
  String inviteMessageClient(String link) {
    return 'Je t\'invite à essayer Hand : tu publies ton besoin (plombier, électricien, peintre…), les artisans proches te proposent leur prix et tu choisis. Télécharge l\'application ici : $link';
  }

  @override
  String inviteMessageArtisan(String link) {
    return 'Tu es artisan ? Avec Hand, tu reçois des demandes de clients près de chez toi et tu proposes ton prix. Inscris-toi ici : $link';
  }

  @override
  String get homeTitle => 'Accueil';

  @override
  String get modeClient => 'Mode client';

  @override
  String get modeArtisan => 'Mode artisan';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get googleHint =>
      'Avec le compte Gmail de votre téléphone : sans code SMS ni mot de passe.';

  @override
  String get orWithPhone => 'ou avec votre numéro';

  @override
  String get phoneForCallsLabel => 'Votre numéro de mobile';

  @override
  String get phoneForCallsHelp =>
      'Il sert au client et à l\'artisan pour s\'appeler. Il ne pourra plus être changé ensuite.';

  @override
  String get typePrice => 'Saisir mon prix';

  @override
  String get typePriceTitle => 'Votre prix (main-d\'œuvre)';

  @override
  String get methodPhone => 'Numéro de téléphone';

  @override
  String get methodGoogle => 'Adresse e-mail';

  @override
  String get orWord => 'ou';

  @override
  String get feedbackTitle => 'Signaler un problème';

  @override
  String get feedbackIntro =>
      'Un bug, quelque chose de difficile à comprendre, une idée ? Écrivez-nous : chaque remarque nous aide à améliorer Hand.';

  @override
  String get feedbackBug => 'Problème';

  @override
  String get feedbackIdea => 'Idée';

  @override
  String get feedbackOther => 'Autre';

  @override
  String get feedbackMessageLabel => 'Votre message';

  @override
  String get feedbackMessageHint =>
      'Ex. : sur l\'écran des offres, le bouton Accepter ne marche pas.';

  @override
  String get feedbackTooShort =>
      'Décrivez en quelques mots (10 caractères minimum).';

  @override
  String get feedbackAddScreenshot => 'Joindre une capture d\'écran';

  @override
  String get feedbackScreenshotAdded => 'Capture d\'écran jointe';

  @override
  String get feedbackScreenshotHelp =>
      'Astuce : faites une capture (boutons Marche + Volume bas), puis choisissez-la ici.';

  @override
  String get feedbackSend => 'Envoyer';

  @override
  String get feedbackSent =>
      'Merci ! Votre message a bien été envoyé à l\'équipe Hand.';

  @override
  String get feedbackError =>
      'Impossible d\'envoyer le message. Vérifiez votre connexion et réessayez.';

  @override
  String get tabFeedback => 'Retours';

  @override
  String get feedbackEmpty => 'Aucun retour à traiter.';

  @override
  String get feedbackSeeScreenshot => 'Voir la capture';

  @override
  String get introSkip => 'Passer';

  @override
  String get introNext => 'Suivant';

  @override
  String get introStart => 'Commencer';

  @override
  String get intro1Title => 'Publiez votre besoin';

  @override
  String get intro1Body =>
      'Plombier, électricien, peintre… Décrivez le problème avec une photo ou un message vocal, et proposez votre prix si vous voulez.';

  @override
  String get intro2Title => 'Recevez des offres';

  @override
  String get intro2Body =>
      'Les artisans proches vous répondent avec leur prix et leur délai. Comparez leurs notes et leurs interventions.';

  @override
  String get intro3Title => 'Choisissez et suivez';

  @override
  String get intro3Body =>
      'Acceptez l\'offre qui vous convient, suivez l\'artisan jusqu\'à chez vous, payez en espèces puis notez-le.';

  @override
  String get tabStats => 'Stats';

  @override
  String get statsUsers => 'Inscrits';

  @override
  String get statsRequests => 'Demandes publiées';

  @override
  String get statsJobs => 'Interventions';

  @override
  String get statsArtisans => 'Artisans';

  @override
  String get statsToHandle => 'À traiter';

  @override
  String get statsToday => 'Aujourd\'hui';

  @override
  String get stats7Days => '7 derniers jours';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsMatched => 'Artisan choisi';

  @override
  String get statsDone => 'Terminées';

  @override
  String get statsOnline => 'Disponibles maintenant';

  @override
  String get statsApproved => 'Validés';

  @override
  String get statsPending => 'En attente';

  @override
  String get statsPullHint => 'Tirez vers le bas pour mettre à jour.';

  @override
  String get statsError => 'Impossible de charger les statistiques.';

  @override
  String get counterOfferButton => 'Proposer mon prix';

  @override
  String get counterDialogTitle => 'Proposer votre prix';

  @override
  String counterDialogBody(String name, int price) {
    return '$name demande $price DH. Proposez un prix plus bas : il pourra l\'accepter ou garder son prix.';
  }

  @override
  String counterLeft(int count) {
    return 'Propositions restantes : $count';
  }

  @override
  String get counterSend => 'Envoyer ma proposition';

  @override
  String get counterSentSnack => 'Proposition envoyée à l\'artisan.';

  @override
  String counterPendingLabel(int price, String name) {
    return 'Votre proposition : $price DH · en attente de la réponse de $name';
  }

  @override
  String counterAcceptedLabel(String name) {
    return '$name a accepté votre prix.';
  }

  @override
  String counterDeclinedLabel(String name) {
    return '$name garde son prix.';
  }

  @override
  String get counterError => 'Impossible d\'envoyer la proposition. Réessayez.';

  @override
  String counterReceived(int price) {
    return 'Le client propose $price DH';
  }

  @override
  String counterReceivedHint(int price) {
    return 'Votre offre : $price DH. Acceptez son prix ou gardez le vôtre.';
  }

  @override
  String acceptCounter(int price) {
    return 'Accepter $price DH';
  }

  @override
  String get keepMyPrice => 'Garder mon prix';

  @override
  String get counterAcceptedSnack =>
      'Prix accepté. Le client peut maintenant vous choisir.';

  @override
  String get counterKeptSnack => 'Vous gardez votre prix.';

  @override
  String counterSectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients proposent un autre prix',
      one: 'Un client propose un autre prix',
    );
    return '$_temp0';
  }

  @override
  String get otherRequestsTitle => 'Autres demandes';

  @override
  String get offerAlreadyDeclined => 'Votre offre déjà refusée';

  @override
  String get offerAlreadyWithdrawn =>
      'Vous avez retiré votre offre : impossible d\'en envoyer une nouvelle pour cette demande.';

  @override
  String declinedOffersTitle(int count) {
    return 'Offres refusées ($count)';
  }

  @override
  String get reconsiderOffer => 'Reprendre cette offre';

  @override
  String get offerReconsideredSnack =>
      'Offre reprise : vous pouvez l\'accepter ou proposer votre prix.';

  @override
  String get artisanOnline => 'Disponible';

  @override
  String get artisanOffline => 'Hors ligne';

  @override
  String get republishRequest => 'Republier la demande';

  @override
  String get republishHint =>
      'Une nouvelle demande est préparée avec les mêmes informations. Ajoutez à nouveau vos photos ou votre vocal si besoin.';

  @override
  String get chatWithClient => 'Discussion avec le client';

  @override
  String chatWithArtisan(String name) {
    return 'Discussion avec $name';
  }

  @override
  String get askClient => 'Poser une question au client';

  @override
  String get messageArtisan => 'Message';

  @override
  String get chatHint => 'Écrire un message…';

  @override
  String get chatEmptyArtisan =>
      'Besoin de précisions ? Posez vos questions au client : détails du problème, photos, accès…';

  @override
  String get chatEmptyClient => 'Aucun message pour l\'instant.';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatAddPhoto => 'Envoyer une photo';

  @override
  String get chatRecordVoice => 'Message vocal';

  @override
  String get chatCancelVoice => 'Annuler';

  @override
  String get chatSendVoice => 'Envoyer le vocal';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatVoice => 'Message vocal';

  @override
  String get chatClosed =>
      'Discussion fermée : cette demande n\'est plus en cours.';

  @override
  String get chatUnavailable => 'Cette demande n\'est plus disponible.';

  @override
  String get chatSendError => 'Message non envoyé. Vérifiez votre connexion.';

  @override
  String get chatSectionTitle => 'Questions des artisans';

  @override
  String get chatNew => 'Nouveau message';
}
