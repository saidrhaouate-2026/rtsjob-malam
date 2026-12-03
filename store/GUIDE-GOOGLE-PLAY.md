# Publier Mâlem sur Google Play — guide pas à pas

## 0. Ce qu'il vous faut
- Un compte **Google Play Console** (25 $ une seule fois) : https://play.google.com/console
- Le fichier **app-release.aab** (envoyé dans la conversation).
- La **clé de signature** (fichier `malem-upload.jks` + mots de passe) : à garder en lieu sûr
  (Google Drive privé + clé USB). Elle sert à envoyer chaque nouvelle version.

## 1. Créer l'application
Play Console → **Créer une application**
- Nom : **Mâlem**
- Langue par défaut : **Français (France) – fr-FR**
- Application (pas jeu), **Gratuite**
- Cocher les déclarations.

## 2. Fiche du Play Store (Croissance → Présence sur le Store → Fiche principale)
- **Description courte** (80 car. max) :
  > Trouvez un artisan près de chez vous : plombier, électricien, peintre… au bon prix.
- **Description complète** :
  > Mâlem met en relation les clients et les artisans du Maroc.
  >
  > • Publiez votre demande en quelques secondes : métier, photos, message vocal, adresse.
  > • Proposez votre prix (facultatif).
  > • Les artisans proches vous envoient leurs offres : prix, délai, note, nombre d'interventions.
  > • Choisissez l'offre qui vous convient et suivez l'intervention étape par étape.
  > • Payez l'artisan en espèces, puis notez-le.
  >
  > 16 métiers : plomberie, électricité, peinture, menuiserie, climatisation, serrurerie,
  > maçonnerie, carrelage, plâtre/gebs, aluminium, ferronnerie, étanchéité, électroménager,
  > jardinage, ménage, déménagement.
  >
  > Vous êtes artisan ? Recevez des demandes près de chez vous, proposez votre prix et
  > développez votre clientèle. Comptes artisans vérifiés par notre équipe.
  >
  > Application en français et en arabe.
- **Icône** : `store/icone-play-512.png`
- **Image de présentation** : `store/banniere-play-1024x500.png`
- **Captures d'écran du téléphone** : au moins 2 (faites-les sur votre téléphone :
  accueil client, offres reçues, demandes artisan, profil et gains).
- Catégorie : **Maison et intérieur** (ou « Outils »). E-mail de contact : malem.contacte@gmail.com

## 3. Contenu de l'application (Règles → Contenu de l'application)
| Rubrique | Réponse |
|---|---|
| Règles de confidentialité | https://malam-a1f50.web.app/confidentialite |
| Accès à l'application | « Tout ou partie des fonctionnalités sont limitées » → donner un compte de test : numéro **0600000001**, code **123456** |
| Annonces | Non, pas de publicité |
| Classification du contenu | Questionnaire : catégorie « Utilitaire / Autre », répondre Non partout sauf « les utilisateurs peuvent interagir » → Oui |
| Public cible | **18 ans et plus** |
| Application d'actualités | Non |
| Applications gouvernementales | Non |
| Fonctionnalités financières | Aucune |
| Santé | Non |
| Suppression de compte | Oui. URL : https://malam-a1f50.web.app/suppression-compte |

### Sécurité des données (Data safety)
- Collecte des données : **Oui**. Chiffrées en transit : **Oui**. Suppression possible : **Oui**.
- Données collectées (toutes « nécessaires au fonctionnement », non partagées, non vendues) :
  - **Infos personnelles** : Nom, Numéro de téléphone, Identifiants utilisateur.
  - **Position** : Position précise (fonctionnalité de l'app).
  - **Photos et vidéos** : Photos (demandes, profil, réalisations).
  - **Fichiers audio** : Enregistrements vocaux (message vocal de la demande).
  - **Messages** : Autres contenus générés (descriptions, avis).
  - **Identifiants de l'appareil** : pour les notifications.
  - **Infos et performances de l'appli** : Journaux de plantage, Diagnostics
    (Firebase Crashlytics).
- Partage avec des tiers : **Non** (Google Firebase est un sous-traitant, pas un partage).

## 4. Envoyer la version
1. **Tests → Test interne** → Créer une version → téléverser `app-release.aab`.
2. Accepter **la signature d'application par Google Play** (recommandé).
3. Ajouter des testeurs (votre adresse Gmail) → lien d'installation.
4. Quand tout va bien : **Production** → Créer une version → même fichier → Envoyer pour examen
   (quelques jours la première fois).

> Nouveau compte développeur personnel : Google peut exiger un **test fermé avec 12 testeurs
> pendant 14 jours** avant la production. Prévoyez 12 proches avec un compte Gmail.

## 5. IMPORTANT après l'envoi : empreintes pour la connexion par SMS
Play Console → **Tester et publier → Intégrité de l'application → Signature de l'application** :
copier les empreintes **SHA-1** et **SHA-256** de la « clé de signature d'application »,
puis les ajouter dans **Firebase → Paramètres du projet → votre application Android**.
Ajouter aussi celles de la clé d'importation :
- SHA-1   `44:24:C7:5A:F2:83:88:D0:70:4F:B2:84:B6:C6:44:F9:80:83:62:C9`
- SHA-256 `67:73:5E:86:37:0B:E9:7F:4C:9F:92:96:62:92:A3:F5:32:47:0B:FE:BE:15:3E:EE:14:99:F3:08:DF:B7:58:E6`

Sans cela, la connexion par SMS ne marchera pas dans la version téléchargée du Play Store.
