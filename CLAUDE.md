# Hand — application de mise en relation clients / artisans (RTSJOB)

> **Nom de marque : « Hand »** (en arabe : « هاند »). C'est le seul nom à utiliser partout :
> application, fiche Google Play, publicités, réseaux sociaux. L'ancien nom de travail
> « Mâlem » n'est plus utilisé (il reste seulement dans des noms internes du code, ex. `MalemApp`).

> Ce fichier est lu automatiquement par Claude Code. Placez-le à la racine du projet.
> Il décrit le produit, la technique et l'ordre de construction.

## 1. Le produit en une phrase

Un client publie une demande (plomberie, électricité, peinture…) et propose un prix ;
les artisans proches répondent chacun avec leur prix et leur délai ; le client choisit
(modèle « InDrive » appliqué aux artisans). Marché : Maroc, lancement à Tanger.

## 2. Choix techniques (à respecter)

- **Application mobile** : Flutter (Dart), une seule base de code Android + iOS.
  Android en priorité.
- **Backend** : Firebase
  - Authentification par numéro de téléphone, format +212 : code SMS une seule fois à
    l'inscription (et pour « mot de passe oublié »), puis connexion numéro + mot de passe
    (fournisseur e-mail/mot de passe de Firebase, adresse technique tirée du numéro).
  - Cloud Firestore (base de données temps réel).
  - Firebase Storage (photos, messages vocaux).
  - Firebase Cloud Messaging (notifications push).
  - Cloud Functions (TypeScript) pour la logique sensible (attribution, notifications, notes).
- **Gestion d'état** : Riverpod. **Navigation** : go_router.
- **Carte / localisation** : google_maps_flutter + geolocator ; recherche par distance
  avec geohash (package geoflutterfire_plus).
- **Langues** : français et arabe (RTL) dès le départ, via flutter_localizations / ARB.
  Prévoir la darija plus tard.
- **Une seule application** avec deux modes : « Client » et « Artisan »
  (choix à l'inscription, l'artisan peut aussi être client).
- Code propre, organisé par fonctionnalité (`lib/features/<feature>/`), tests unitaires
  pour la logique métier.

## 3. Identité visuelle (reprendre la maquette)

- Client (thème clair) : fond `#F6F4EF`, texte `#17211E`, accent bleu `#2563EB`,
  surfaces blanches, bordures `#E6E1D6`.
- Artisan (thème sombre) : fond `#121A18`, cartes `#1D2724`, accent orange `#F2A33A`.
- Polices : Space Grotesk (titres), Inter (texte). Coins arrondis 14–18 px.
  Zones tactiles ≥ 44 px. Pas d'emoji comme icônes.

## 4. Modèle de données (Firestore)

```
users/{uid}
  role: "client" | "artisan"
  name (« Prénom Nom »), firstName, lastName, termsVersion, termsAcceptedAt,
  phone, city (liste fermée, cf. moroccan_city.dart), district,
  photoUrl (chemin Storage users/{uid}/…, facultatif), createdAt, fcmToken

artisans/{uid}
  trades: ["plomberie", "electricite", ...]   // 16 métiers (trade.dart = firestore.rules)
  bio, yearsExperience
  verified: { cin: bool, phone: bool }      // validé par l'admin uniquement
  status: "pending" | "approved" | "suspended"
  online: bool
  location: { geohash, lat, lng }
  ratingSum: number, ratingCount: number, jobsCount: number
  // note moyenne = ratingSum / ratingCount (calculée ; additions vérifiées par les règles,
  // sans Cloud Function pour rester sur le forfait gratuit)
  portfolio: [photoUrl]

requests/{requestId}
  clientId, trade, description, photos: [chemin], voiceUrl   // chemins dans Firebase Storage
  // (requests/{id}/photo_N.jpg, vocal.m4a) ; 3 photos max, vocal ≤ 60 s
  address, location: { geohash, lat, lng }
  when: "now" | "today" | { scheduledAt }
  clientPrice: number | null          // en DH
  status: "open" | "assigned" | "on_the_way" | "on_site" | "done" | "cancelled"
  assignedArtisanId, acceptedOfferId, agreedPrice (prix de l'offre acceptée), doneAt
  relaunchCount   // relances par le client après 30 min (3 max)
  // contact/client { phone } : lisible par le client et l'artisan choisi
  // startCode (4 chiffres) : rangé à part dans requests/{id}/private/start,
  // lisible par le client seulement (l'artisan le reçoit du client sur place)
  createdAt, expiresAt   // expiresAt = createdAt + 30 min, calculé (pas stocké) :
                         // l'heure du téléphone n'est jamais utilisée

requests/{requestId}/offers/{artisanId}   // id = uid de l'artisan : 1 offre max
  artisanId, artisanName, artisanPhone, price, etaMinutes, message
  artisanRatingSum, artisanRatingCount, artisanJobs, artisanVerified, artisanLocation,
  artisanPhoto
  // copie de la fiche artisan, vérifiée par les règles (le client ne lit pas artisans/)
  status: "pending" | "accepted" | "declined" | "withdrawn"
  createdAt

publicArtisans/{uid}   // carte des clients : écrit par une Cloud Function seulement
  firstName, trades, ratingSum, ratingCount, jobsCount, verified,
  location (arrondie ≈ 500 m), cell (geohash 4), updatedAt
  // présent seulement si l'artisan est approuvé, en ligne et localisé

reviews/{requestId}_{fromUid}   // un avis par personne et par intervention
  requestId, fromUid, toUid, stars (1–5), comment, createdAt

requests/{requestId}/tracking/artisan   // { lat, lng, updatedAt } pendant « En route »
  // écrit par l'artisan choisi (écran ouvert, 15 s min.), lu par le client

reports/{id}   // signalements : fromUid, targetUid, targetName, kind, reason, refId,
               // comment, status (open/resolved), createdAt — lus par l'admin seulement

blocks/{bloqueur}_{bloqué}   // blockerUid, blockedUid, blockedName, createdAt
  // un artisan bloqué par un client ne peut plus lui faire d'offre

admins/{uid}   // un document par administrateur, créé à la main dans la console
               // (jamais modifiable depuis l'application)
```

Règles de sécurité Firestore obligatoires :
- un client ne lit/modifie que ses demandes ;
- un artisan approuvé lit les demandes `open` de ses métiers ; il ne crée que ses propres offres ;
- seul l'admin modifie `verified` et `status` d'un artisan ;
- les prix doivent être des nombres positifs.

## 5. Écrans (version 1)

Client :
1. **Accueil** — choix du métier (6 tuiles), recherche, bouton vocal, « Dépannage urgent »,
   dernière demande.
2. **Nouvelle demande** — photo, message vocal (≤ 60 s), description, adresse (GPS ou
   saisie), quand (Maintenant / Aujourd'hui / Planifier), prix proposé facultatif.
3. **Offres reçues** — liste en temps réel : nom, badge vérifié, note, nb d'interventions,
   distance + délai, prix, message ; boutons Refuser / Accepter ; compte à rebours.
4. **Suivi** — carte avec position de l'artisan, étapes (Acceptée → En route → Sur place
   → Terminé), code de début, appeler / message, détail du prix, annuler.
5. **Notation** après intervention.

Artisan :
6. **Demandes à proximité** — interrupteur Disponible / Hors ligne, résumé du jour,
   cartes de demandes (écouter le vocal, voir les photos), « Accepter le prix client »
   ou « Proposer mon prix ».
7. **Proposer son prix** — boutons −/+ par 10 DH, raccourcis, délai (15 / 30 / 45 / 60 min),
   message, envoyer.
8. **Profil et gains** — vérifications, gains de la semaine, réalisations (photos), avis.

Commun : inscription par téléphone, choix du rôle, profil, notifications.

Admin (simple, peut être une page web Flutter Web ou la console Firebase au début) :
valider / suspendre un artisan, voir les demandes.

## 6. Logique métier

- Quand une demande est créée, une Cloud Function notifie les artisans **approuvés,
  en ligne, du bon métier, dans un rayon de 5 km** (élargir à 10 km si aucune offre
  après 5 min).
- Une demande reste ouverte 30 min par défaut ; ensuite `expiresAt` → plus d'offres.
- Un artisan ne peut faire qu'une offre par demande (modifiable tant qu'elle est `pending`).
- Accepter une offre : passe la demande en `assigned`, l'offre en `accepted`, les autres
  en `declined`, génère le `startCode`, notifie tout le monde (transaction).
- L'artisan saisit le `startCode` du client pour passer en `on_site`.
- Après `done`, le client et l'artisan peuvent se noter ; mise à jour de `rating`
  par Cloud Function.
- Paiement : **espèces uniquement** en version 1. Le prix affiché = main-d'œuvre ;
  les pièces sont à part.

## 7. Ordre de construction (une étape à la fois, tester avant de passer à la suite)

1. Créer le projet Flutter, thèmes clair/sombre, polices, navigation, langues FR/AR.
2. Brancher Firebase ; inscription par téléphone ; choix du rôle ; profil.
3. Écrans client : accueil + nouvelle demande (avec envoi photo et vocal).
4. Écrans artisan : demandes à proximité + proposer son prix.
5. Offres en temps réel côté client + acceptation (transaction).
6. Suivi d'intervention + code de début + notation.
7. Notifications push (Cloud Functions + FCM).
8. Écran admin de validation des artisans.
9. Règles de sécurité Firestore + tests.
10. Préparer la publication Google Play (icône, nom, politique de confidentialité,
    build release signé), puis iOS.

## 8. Hors périmètre de la version 1

Paiement en ligne, abonnement / commission automatique, chat intégré complet
(utiliser l'appel et WhatsApp au début), darija vocale automatique.
(Villes : liste des grandes villes du Maroc dans le profil ; la mise en relation
reste par distance GPS.)

## 9. Consignes pour Claude Code

- Expliquer chaque étape en français simple : le porteur du projet n'est pas développeur.
- Avant d'installer quelque chose ou de modifier beaucoup de fichiers, dire ce qui va être fait.
- Ne jamais écrire de clés secrètes dans le code ; utiliser les fichiers de config Firebase
  et les ajouter au `.gitignore` si nécessaire.
- Après chaque étape : lancer l'application sur l'émulateur Android et dire comment tester.
- Site web (handmaroc.com) : les pages de `hosting/` sont bilingues (classes `ar` / `fr`) et se
  modifient à la main. Au `firebase deploy`, `tool/site/publier.mjs` fabrique `dist-site/` (dossier
  réellement publié) : une page par langue (`/clients` arabe, `/fr-clients` français), titres et
  descriptions SEO, hreflang, schema.org, sitemap. Vérifier avec `node tool/site/publier.mjs` avant de déployer.
- Nouvelle page ou nouvel article « Conseils » : copier un article existant (ex. `hosting/fuite-eau-que-faire.html`),
  remplir les balises `<meta name="hand:titre-ar|desc-ar|titre-fr|desc-fr|fil-ar|fil-fr|parent|article">` du `<head>`
  (lues par le script : aucune autre modification), puis ajouter la carte de l'article dans `hosting/conseils.html`.
  Articles : pas de prix inventés, gestes sans danger seulement (électricité, gaz), relecture par le porteur du projet.
- **Mémoire du projet** : lire `ETAT-DU-PROJET.md` au début de chaque session (décisions du porteur,
  ce qui est fait, ce qui reste) et le mettre à jour quand une étape change.
