# Aniesse Hub — horloge vocale

Application Android Flutter avec une horloge en temps réel, une interface en
français et en anglais, la lecture vocale de l’heure et une option d’annonce
automatique à chaque heure.

## Fonctionnalités

- Choix FR / EN mémorisé sur l’appareil.
- Lecture à la demande et annonce à l’heure juste lorsque l’application est
  ouverte.
- Affichage de l’horloge et préférences disponibles sans connexion Internet.
- Bannière AdMob configurée avec les identifiants de test Google.
- Application Android autonome, sans compte utilisateur ni serveur.

La synthèse vocale hors ligne dépend du moteur et des voix installés sur le
téléphone. Dans les paramètres Android, installez les voix françaises et/ou
anglaises et activez les données vocales hors ligne. L’annonce automatique ne
se déclenche pas lorsque l’application est en arrière-plan ou fermée.

## Structure du projet

```text
lib/
  app.dart
  main.dart
  models/
    app_language.dart
  screens/
    clock_screen.dart
  services/
    preferences_service.dart
    speech_service.dart
  widgets/
    ad_banner.dart
android/
  app/
    build.gradle.kts
    src/main/AndroidManifest.xml
test/
  widget_test.dart
```

## Préparer l’environnement

1. Installez Flutter (canal stable), le SDK Android et les outils Android
   nécessaires, puis acceptez les licences Android :

   ```sh
   flutter doctor
   flutter doctor --android-licenses
   ```

2. À la racine du projet, téléchargez les dépendances :

   ```sh
   flutter pub get
   ```

3. Vérifiez le code et lancez les tests :

   ```sh
   flutter analyze
   flutter test
   ```

4. Branchez un appareil Android avec le débogage USB activé ou démarrez un
   émulateur, puis lancez l’application :

   ```sh
   flutter run
   ```

## Générer l’APK installable

Depuis la racine du projet :

```sh
flutter build apk --release
```

Le fichier est généré ici :

```text
build/app/outputs/flutter-apk/app-release.apk
```

Pour générer un APK séparé et plus léger pour chaque architecture :

```sh
flutter build apk --release --split-per-abi
```

Les fichiers résultants sont dans le même dossier. Pour une installation
manuelle, copiez l’APK sur l’appareil Android et autorisez l’installation pour
la source utilisée. Avant une publication, configurez votre propre clé de
signature de version dans Gradle ; la configuration de démarrage utilise la
signature de débogage.

## Configurer les publicités avant publication

Le projet utilise volontairement les identifiants de test AdMob :

- ID d’application Android : `ca-app-pub-3940256099942544~3347511713`
- ID de bannière : `ca-app-pub-3940256099942544/6300978111`

Avant la mise en production, créez votre application et votre unité de
publicité dans AdMob, remplacez ces deux valeurs respectivement dans
`android/app/src/main/AndroidManifest.xml` et `lib/widgets/ad_banner.dart`,
puis renseignez les consentements et déclarations de confidentialité requis
pour votre public et votre région. Les publicités nécessitent une connexion
Internet ; elles ne bloquent pas le fonctionnement hors ligne de l’horloge.
