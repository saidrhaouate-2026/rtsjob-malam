# Mâlem (RTSJOB)

Application Flutter de mise en relation clients / artisans. Voir `CLAUDE.md` pour le cahier des charges.

## Lancer l'application sur votre PC

1. Installer Flutter : https://docs.flutter.dev/get-started/install (choisir Android).
2. Installer Android Studio et créer un émulateur (Device Manager → Pixel, Android 14+).
3. Dans ce dossier :

```bash
flutter pub get
flutter run
```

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
