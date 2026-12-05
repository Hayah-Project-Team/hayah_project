# HAYAH ---> Idea By @mariammubarakIT


Flutter application for the HAYAH blood donation project. The current Team Leader delivery includes the donor eligibility screen and the shared Firebase project setup.

## Run the app

```sh
flutter pub get
flutter run
```

Firebase startup is configured for Android and iOS. The app initializes Firebase in `lib/main.dart`; registered app options are in `lib/firebase_options.dart`.

### Run on Chrome

The Flutter web platform files are in `web/`. The HAYAH Web app is registered in Firebase project `hayah-5a54b`, and its options are included in `lib/firebase_options.dart`. Run the app with:

```sh
flutter run -d chrome
```

## Firebase project

- Project: `HAYAH` (`hayah-5a54b`)
- Authentication: Email/Password provider enabled
- Cloud Firestore: Standard edition, production mode, region `me-central2` (Dammam)
- Cloud Messaging: Firebase Cloud Messaging API (V1) enabled
- Android app ID: `com.example.hayah_project`
- iOS bundle ID: `com.example.hayahProject`

Platform configuration files are stored at `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. They contain Firebase client configuration values. Protect app data with Firebase Authentication and Firestore security rules; these files do not secure database access by themselves.

Firestore was created in production mode, which denies client reads and writes until the team defines and publishes collection rules.

For iOS push delivery, add an Apple Push Notification authentication key in Firebase Project Settings > Cloud Messaging. That credential was not available during this setup.

## Team Leader scope

- `lib/screens/eligibility_screen.dart`: donor eligibility screen (screen 5)
- `lib/main.dart`: app entry point, Arabic locale/theme, and eligibility route
- `lib/firebase_options.dart`: Firebase options for the registered mobile apps

Changes for other screens and feature tasks should be made by their assigned team members.
