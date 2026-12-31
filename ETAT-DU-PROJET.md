# Hand — état du projet (mémoire entre les sessions)

> À lire au début de chaque session, et à mettre à jour quand une étape change.
> Dernière mise à jour : 13 décembre 2026.

## Décisions du porteur du projet (à respecter)

- **Pendant la validation Google Play, l'application ne change pas.** Les améliorations de
  l'application viendront après le lancement public.
- **Toujours envoyer un APK de test au porteur du projet avant tout envoi à Google Play**
  (« ENVOYER UN TEST POUR MOI AVANT PARTAGER AVEC GOOGLE PLAY STORE »).
- Modifier `pubspec.yaml` sur `main` lance l'envoi à Google Play : le travail sur l'application
  se fait sur une branche. Le site et les règles peuvent aller sur `main` (publication Firebase
  automatique), **après accord du porteur sur un aperçu**.
- **handmaroc.com est le seul site officiel.** malam-a1f50.web.app redirige vers handmaroc.com,
  sauf la page admin (https://malam-a1f50.web.app/admin), qui reste là.
- Ne jamais demander ni accepter les mots de passe (réseaux sociaux, LWS…).
- Identifiants techniques à ne jamais changer : paquet `ma.rtsjob.malem`, paquet Dart `malem`,
  projet Firebase `malam-a1f50`, clé `malem-upload.jks`.

## Coordonnées publiques de Hand

- E-mail : hand.app.contact@gmail.com
- WhatsApp : +212 6 75 00 21 24
- Facebook : https://www.facebook.com/share/1JTXPd9rnR/
- Instagram : https://www.instagram.com/hand.app.contact/
- TikTok : https://www.tiktok.com/@hand33213

## Fait

| Domaine | Étape | Date |
|---|---|---|
| Application | Étapes 1 à 9 du plan (CLAUDE.md §7) ; version 1.24.1 (47) envoyée en test sur Google Play | 11/12 |
| Application | Vérification : analyse sans problème, 135 tests appli, 87 tests de règles, 10 tests des fonctions | 13/12 |
| Domaine | handmaroc.com acheté chez LWS ; DNS : A @ 199.36.158.100, TXT hosting-site, TXT google-site-verification (ne jamais supprimer), CNAME www → malam-a1f50.web.app | 12/12 |
| Search Console | Propriété de domaine handmaroc.com validée | 12/12 |
| Firebase Hosting | handmaroc.com et www.handmaroc.com « Connecté » | 12/12 |
| Site | Site Hand en ligne (accueil, clients, artisans, avis, contact) | 12/12 |
| Site | « Bientôt sur Google Play » + liste « Prévenez-moi » (`siteWaitlist`, onglet admin), Hand en bref, captures en français, WhatsApp, réseaux sociaux, QR code | 12/12 |
| Site | SEO : textes alternatifs des 16 métiers, schema Service sur les pages métiers, réseaux sociaux (sameAs) et téléphone dans Organization, dates réelles dans le sitemap (historique git complet au déploiement), description + canonical des pages légales. Reste : enrichir le contenu des pages métiers et publier de nouveaux articles « Conseils » (relecture du porteur) | 13/12 |
| Site | Article Conseils « Évier ou lavabo bouché : que faire ? » (AR/FR), validé par le porteur, lié depuis Conseils et la page plombier | 13/12 |
| Site | Article Conseils « Peinture : les nouvelles tendances 2027 » (AR/FR), 5 photos d'illustration générées avec Figma (fichier « Hand – photos article peinture »), filtre « Décoration » dans Conseils, validé par le porteur | 13/12 |
| Site | Article Conseils « Grand ménage avant Ramadan » (AR/FR), 3 photos d'illustration (Figma), lié depuis la page ménage, validé par le porteur. Date de Ramadan donnée comme prévision (8 ou 9 février 2027) : à vérifier après l'annonce officielle | 13/12 |
| Admin | Couleurs simples (bleu, jaune, vert, rouge) avec écriture noire, effet net au survol, bouton « Voir le site » en haut du menu, bouton « Retour en haut », titres du menu agrandis : fichier séparé hosting/admin-couleurs.js chargé après admin-moderne.js (surcharge les couleurs seulement), validé par le porteur | 13/12 |
| Site | Search Console : « Page avec redirection » = variantes http/www de l'accueil, normal (rien à corriger). robots.txt bloque /__/ (fichiers Firebase explorés par Google). Sitemap renvoyé et indexation demandée pour les pages « Détectées / Explorées, non indexées » | 17/12 |
| Site | SEO et vitesse : logo WebP 6 Ko, largeur/hauteur sur chaque image (ajoutées par `publier.mjs`), photo du haut préchargée, polices Google non bloquantes, contraste des textes bleu clair, 15 titres/descriptions ajustés (≤ 160 car.), données structurées CollectionPage (Métiers, Conseils) et ContactPage, aperçu de partage des pages légales et « Télécharger ». Lighthouse mobile : SEO 100, accessibilité 100, vitesse 96–100. À voir : « Télécharger » renvoie vers Google Play avant l'ouverture publique | 17/12 |
| Site | 5 pages « Explorées, non indexées » enrichies (peintre, ferronnier, métiers, clients, avis) : texte utile FR/AR, FAQ +2 questions (peintre, ferronnier), titres/descriptions uniques ; description de « Avis » corrigée (plus de mention d'avis réels inexistants). À faire : demander l'indexation de ces 5 pages dans Search Console | 19/12 |
| Site | Article « Étanchéité de terrasse avant les pluies » (/fr-etancheite-terrasse-pluies), français seulement : `publier.mjs` accepte `<meta name="hand:langues" content="fr">` (pas de page arabe ni de hreflang, bouton de langue → /conseils). Commentaire « PRIX À AJOUTER » laissé, aucun prix. À faire : version arabe, prix éventuels, demander l'indexation | 23/12 |
| Site | Article « Disjoncteur qui saute » (/fr-disjoncteur-qui-saute), français seulement ; carte Dépannage, liens depuis Électricien (FR) et l'article Étanchéité. À faire : version arabe, demander l'indexation | 25/12 |
| Site | Article « Infiltration d'eau au plafond » (/fr-infiltration-eau-plafond), français seulement ; carte Dépannage, lien depuis Étanchéité à Tanger (FR). À faire : version arabe, demander l'indexation | 28/12 |
| Site | Article « Porte bloquée ou clé perdue » (/fr-porte-bloquee-cle-perdue), français seulement ; carte Dépannage, lien depuis Serrurier à Tanger (FR). À faire : version arabe, demander l'indexation | 31/12 |
| Visibilité | Pas de fiche Google Business pour Hand (règles Google : mise en relation / en ligne non éligibles). Kit prêt (doc « Hand Maroc – kit de visibilité et de lancement ») : fiche Google Play FR/AR, biographies Facebook/Instagram/TikTok, 4 annuaires marocains, communiqué de presse, message WhatsApp aux artisans. Au lancement Play : remplacer « Bientôt sur Google Play » par le lien | 17/12 |
| Google Cloud | Branding OAuth validé et publié (accueil, confidentialité et conditions sur handmaroc.com ; domaines autorisés malam-a1f50.web.app + handmaroc.com) | 13/12 |
| Firebase Auth | handmaroc.com dans les domaines autorisés | 13/12 |
| Google Cloud | Alerte de budget créée (projet en formule Blaze) | 13/12 |
| Play Console | Site web de la fiche = https://handmaroc.com (d'après le porteur) | — |
| E-mails du site | Chaque message Contact et chaque inscription « Prévenez-moi » est envoyé à hand.app.contact@gmail.com (Cloud Functions + nodemailer). Validation en deux étapes activée sur ce compte ; mot de passe d'application « Site Hand » collé par le porteur dans l'admin (config/mail, jamais lisible). Test réussi le 24/12 | 24/12 |

## À faire

1. **Play Console** : vérifier que les règles de confidentialité = https://handmaroc.com/confidentialite
   et que la suppression du compte = https://handmaroc.com/suppression-compte.
2. **Test fermé** : **12 testeurs inscrits atteints le 24/12** (cause du retard : lien du test INTERNE envoyé au début ; bon lien https://play.google.com/apps/testing/ma.rtsjob.malem). Le 26/12 : redescendu à 10 (2 départs). **Repassé à ≥ 12 le 27/12** → les 14 jours courent depuis le 27/12 : demande de production possible vers le **10/01/2027** si le nombre reste ≥ 12. Recruter jusqu'à 15–20 ; Play Console ne montre pas les noms (demander une capture du lien du test fermé à chacun). Ensuite : aider à répondre aux questions de Google ; la mise en production reste la décision du porteur
   (décision du porteur ; le compte de service n'envoie que sur les pistes de test).
3. **LWS** : activer le renouvellement automatique de handmaroc.com.
4. **Le jour du lancement public** :
   - remettre les boutons « Télécharger sur Google Play » sur le site (aujourd'hui « Bientôt ») ;
   - le porteur prévient les personnes de la liste « Prévenez-moi », puis la supprime (promis sur le site).
5. **Prochaine version de l'application (après validation, APK de test d'abord)** : liens internes ; **position de l'artisan mise à jour automatiquement** (à l'ouverture et toutes les quelques minutes quand l'appli est ouverte) : aujourd'hui elle n'est enregistrée qu'au passage à « Disponible », d'où des demandes non reçues quand l'artisan a changé de quartier (constaté le 25/12 : 3 téléphones artisans, 16 métiers, demande visible seulement après Hors ligne → Disponible). En attendant : consigne aux artisans de refaire Hors ligne → Disponible en changeant de quartier
   vers handmaroc.com au lieu de malam-a1f50.web.app (`lib/features/invite/presentation/invite.dart`,
   `lib/features/profile/domain/app_user.dart`, `lib/features/profile/presentation/profile_form_screen.dart`,
   `test/features/requests/new_request_flow_test.dart`). En attendant, la redirection les fait marcher.
6. **iOS** (plus tard) : compte Apple Developer, fichier `GoogleService-Info.plist`, publication App Store.
7. Après le lancement : améliorations proposées (profil artisan, prix habituel, demande urgente),
   plan de lancement dans le document « Hand – Plan de lancement et feuille de route ».

## Idées en réflexion (pas encore décidées)

- **Hand × RTSJOB** (idée du porteur, 13/12) : RTSJOB est une vraie société d'entretien de bâtiment et
  d'aménagement, avec un bureau. Idée : la faire apparaître sur le site comme partenaire pour les gros
  chantiers (rénovation complète, aménagement), par exemple une page « Projets de rénovation ».
  - Garder la séparation : Hand = petits travaux par des artisans indépendants ; RTSJOB = chantiers
    trop gros pour un seul artisan, pour que les artisans ne la voient pas comme une concurrente.
  - Avantage : confiance (vraie société, vrai bureau), utile aussi pour la fiche Google Business.
  - Moment conseillé : quand assez d'artisans seront inscrits.
  - **Statut : le porteur y réfléchit encore. Ne rien construire sans sa décision.**
