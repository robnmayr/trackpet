# TRACKPET

🇬🇧 English | [🇩🇪 Deutsch](README.de.md)

<p align="center">
  <img src="docs/images/logo.png" alt="TRACKPET logo" width="480">
</p>

**Live healthier, playfully.** TRACKPET is a mobile app that turns healthy habits into a game. You log your water intake and your daily steps, earn the in-app currency *Tracktaler* and use it to feed and dress a virtual pet.

This project received the **People's Choice Award for outstanding project work** at Furtwangen University in 2024.

<p align="center">
  <img src="docs/images/poster.jpg" alt="TRACKPET poster" width="560">
</p>

## Features

- **Water tracking:** log what you drink and see your progress towards a daily goal.
- **Step tracking:** steps are read from Apple Health (iOS) or Google Fit (Android, see [Status](#status-and-limitations)).
- **Personal daily goals:** the water goal is 30 ml per kg of body weight plus a bonus for your activity level. The step goal starts at 5,000 steps plus a bonus for your activity level.
- **Virtual pet:** choose one of five pets (beaver, frog, koala, penguin, pig). It gets hungry over time, so you have to feed and pet it.
- **Tracktaler and shop:** reaching your goals earns Tracktaler. Spend them on food and on more than 20 accessories (hats, glasses, necklaces). The shop is refreshed daily.
- **Statistics:** charts for your water intake (last week) and steps (last year).
- **Avatar editor and profile:** build your own avatar and set age, weight, height and activity level.
- **Reminders and settings:** a daily reminder time, automatic step tracking, vibration and sound toggles.
- **Accounts:** sign-up, login and password reset with Firebase Authentication. Your data is stored locally and synced to Cloud Firestore.

## Screenshots

<p align="center">
  <img src="docs/images/screenshot-home.png" alt="Home" width="200">
  <img src="docs/images/screenshot-overview.png" alt="Overview with shop" width="200">
  <img src="docs/images/screenshot-pet.png" alt="Pet" width="200">
  <img src="docs/images/screenshot-pet-accessory.png" alt="Pet with a hard hat" width="200">
</p>
<p align="center">
  <img src="docs/images/screenshot-statistics.png" alt="Statistics" width="200">
  <img src="docs/images/screenshot-profile.png" alt="Profile" width="200">
  <img src="docs/images/screenshot-avatar.png" alt="Avatar editor" width="200">
  <img src="docs/images/screenshot-settings.png" alt="Settings" width="200">
</p>

The five pets:

<p align="center">
  <img src="docs/images/pet-beaver.png" alt="Beaver" width="110">
  <img src="docs/images/pet-frog.png" alt="Frog" width="110">
  <img src="docs/images/pet-koala.png" alt="Koala" width="110">
  <img src="docs/images/pet-penguin.png" alt="Penguin" width="110">
  <img src="docs/images/pet-pig.png" alt="Pig" width="110">
</p>

## Background

TRACKPET was created between November 2023 and February 2024 as a semester-long assignment in the course "Human-Computer Interaction" (Engineering Psychology, 5th semester, winter term 2023/24) at Furtwangen University. The focus was a simple, clear design with intuitive usability and the integration of gamification.

Created by Robin Mayer. The poster is also available as a [PDF](docs/trackpet-poster.pdf).

## Tech stack

- [Flutter](https://flutter.dev/) and Dart
- [Firebase](https://firebase.google.com/) Authentication and Cloud Firestore
- Local storage with [Hive](https://pub.dev/packages/hive) and [sqflite](https://pub.dev/packages/sqflite)
- [health](https://pub.dev/packages/health) for Apple Health and Google Fit
- [fl_chart](https://pub.dev/packages/fl_chart) for the statistics, [GetX](https://pub.dev/packages/get), [fluttermoji](https://pub.dev/packages/fluttermoji) for the avatar editor, [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) for reminders
- All graphics are vector graphics (SVG) drawn by hand

## Status and limitations

- This is a **university prototype**, not a finished product. It has no automated tests.
- It was developed for and tested on **iPhone (iOS simulator)**. Flutter would allow other platforms, but **Android has never been tested**. The `macos`, `windows`, `linux` and `web` folders are only the default Flutter scaffolding and are not supported (Firebase is not configured for them, and the health plugin targets mobile devices).
- The pubspec.lock pins package versions from 2023/2024. With a much newer Flutter version, some packages (for example `health` or `flutter_local_notifications`) may need updates. This repository has not been rebuilt with a current Flutter release.
- The AI fitness coach **"C.U.R.T."** was planned, but is not implemented. The page only shows the interface.
- The pages "Terms & Conditions", "Privacy Policy" and "Credits" in the settings are empty placeholders.
- The interface is in German only.
- **The Firebase configuration is not included.** You need your own Firebase project (see below). Without it the app cannot start.

## Getting started

### What you need

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, Dart 3.1 or newer)
- For iOS: a Mac with Xcode and [CocoaPods](https://cocoapods.org/). For HealthKit on a real device you also need an Apple developer account.
- For Android: Android Studio with the Android SDK
- A free [Firebase](https://console.firebase.google.com/) account and Node.js (for the Firebase CLI)

### 1. Get the code and install the packages

```bash
git clone https://github.com/robnmayr/trackpet.git
cd trackpet
flutter pub get
```

### 2. Create your own Firebase project

1. In the [Firebase console](https://console.firebase.google.com/), create a project.
2. Under **Build → Authentication**, enable the sign-in method **Email/Password**.
3. Under **Build → Firestore Database**, create a database.
4. Set these security rules (they allow every user to access only their own document, which the app stores as `users/<email>`). They are a starting point and have not been audited:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{email} {
      allow read, write: if request.auth != null && request.auth.token.email == email;
    }
  }
}
```

5. Install the Firebase tools and connect the app to your project:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --ios-bundle-id=YOUR.BUNDLE.ID --android-package-name=com.petrack.petrack
```

`YOUR.BUNDLE.ID` must be a bundle ID that is unique for you, for example `com.yourname.trackpet`. The command overwrites the placeholder `lib/firebase_options.dart` and creates `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. These files are ignored by Git on purpose. Do not publish them with real keys.

### 3. Set up iOS

1. Run `cd ios && pod install && cd ..`, then open `ios/Runner.xcworkspace` in Xcode.
2. In **Runner → Signing & Capabilities**, select your team and set the same bundle ID you used above (the repository still contains the author's bundle ID).
3. Make sure the **HealthKit** capability is enabled.

### 4. Run the app

```bash
flutter run
```

Pick a device when asked. On first start the app asks for permission to read your steps and to send notifications. The iOS simulator has no real step data, so use a real iPhone to see the step tracking.

### What is not in the repository and how to get it back

| Missing | How to recreate it |
|---|---|
| `build/`, `.dart_tool/`, `.flutter-plugins*`, generated plugin files | `flutter pub get`, `flutter run` or `flutter build` |
| `ios/Pods/` | `cd ios && pod install` (also done by `flutter run`) |
| `android/local.properties`, `gradlew` and the Gradle wrapper | created by the Flutter tooling on the first build |
| `lib/firebase_options.dart` (real keys), `google-services.json`, `GoogleService-Info.plist` | `flutterfire configure` (step 2 above) |

## Project structure

```
lib/            app source: pages, widgets, database, Firebase services, algorithms
assets/         SVG graphics: pets, accessories, food, icons, coin
docs/           screenshots, logo, poster
android/ ios/   platform projects
```

## License

- The **source code** is licensed under the [MIT License](LICENSE).
- The **graphics and artwork** (everything in `assets/` and `docs/`) are **all rights reserved**, see [LICENSE-ASSETS.md](LICENSE-ASSETS.md).
- Third-party packages keep their own licenses. The font Nunito is loaded at runtime through the `google_fonts` package. The avatar editor uses the `fluttermoji` package.
