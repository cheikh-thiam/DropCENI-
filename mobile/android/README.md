# Application Android native

La plateforme Android est générée depuis le projet Flutter avant la compilation. Depuis `mobile/`, avec Flutter stable et le SDK Android installés :

```bash
flutter create --platforms=android --org=sn.dropceni .
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Le workflow GitHub Actions publie également `app-debug.apk` comme artefact `dropceni-android-apk`. Cet APK signé avec la clé de débogage est destiné aux essais sur téléphone, pas à une publication Play Store.
