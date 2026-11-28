# Mâlem (RTSJOB)

Application Flutter de mise en relation clients / artisans. Voir `CLAUDE.md` pour le cahier des charges.

## Lancer l'application sur votre PC

1. Installer Flutter : https://docs.flutter.dev/get-started/install (choisir Android).
2. Installer Android Studio et créer un émulateur (Device Manager → Pixel, Android 14+).
3. Copier le fichier Firebase `google-services.json` (console Firebase → Settings →
   Your apps → Mâlem) dans `android/app/`. Il n'est **pas** sur GitHub, volontairement.
4. Dans ce dossier :

```bash
flutter pub get
flutter run
```

Numéro de test (aucun SMS envoyé) : `600000001`, code `123456`.

### Version de démonstration (sans Firebase)

```bash
flutter run -t lib/main_preview.dart
```

N'importe quel numéro 06/07, code `123456`. Les données sont perdues à la fermeture.

### Empreinte SHA-1 (à faire une fois par PC)

Pour que la connexion par SMS fonctionne sur Android, Firebase doit connaître
l'empreinte de la clé de votre PC :

```bash
cd android && ./gradlew signingReport
```

Copier la ligne `SHA1` (variante `debug`) dans la console Firebase →
Settings → Your apps → Mâlem → **Add fingerprint**.

## Règles de sécurité Firestore

Le fichier `firestore.rules` contient les règles. Pour les appliquer : console
Firebase → Firestore → onglet **Rules** → tout remplacer par le contenu du fichier
→ **Publish**.

## Vérifier le code

```bash
flutter analyze
flutter test
```

## Organisation

- `lib/core/` : thèmes, couleurs, navigation, réglages (langue, mode)
- `lib/features/<fonctionnalité>/` : un dossier par partie de l'application
- `lib/l10n/` : textes en français (`app_fr.arb`) et en arabe (`app_ar.arb`)
- `assets/fonts/` : Space Grotesk, Inter, Cairo (licence OFL)
