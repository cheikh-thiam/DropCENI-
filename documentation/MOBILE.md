# Flutter mobile

The Android app is built as a native Flutter APK. The `Android APK` GitHub Actions workflow installs Flutter, Java 17, and the Android SDK, generates the native Android project, analyzes the Dart code, runs widget tests, builds an installable debug APK, and publishes it as the `dropceni-android-apk` artifact for 14 days.

To build locally from `mobile/` with Flutter stable and Android SDK installed:

```bash
flutter create --platforms=android --org=sn.dropceni .
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

The workflow can receive optional `SUPABASE_URL` and `SUPABASE_ANON_KEY` repository Actions secrets. If they are absent, the installable APK displays the existing Supabase setup screen. Never pass a service-role key to a mobile app.

The app includes email/password auth, six-digit signup OTP confirmation, onboarding persistence, authenticated dashboard shell, RLS-backed product/order reads, store creation, and a local FCFA profit calculator.

Social providers, push notifications, realtime messages, offline sync, production signing, and store-subdomain QA require further configuration/implementation. Never add a service-role key to Dart defines.
