# TRACKPET

[🇬🇧 English](README.md) | 🇩🇪 Deutsch

<p align="center">
  <img src="docs/images/logo.png" alt="TRACKPET-Logo" width="480">
</p>

**Gesünder leben, spielend leicht.** TRACKPET ist eine mobile App, die gesunde Gewohnheiten in ein Spiel verwandelt. Du dokumentierst deinen Wasserkonsum und deine täglichen Schritte, verdienst die In-App-Währung *Tracktaler* und fütterst und kleidest damit ein virtuelles Haustier.

Das Projekt wurde 2024 an der Hochschule Furtwangen mit dem **People's Choice Award for outstanding project work** ausgezeichnet.

<p align="center">
  <img src="docs/images/poster.jpg" alt="TRACKPET-Poster" width="560">
</p>

## Funktionen

- **Wasser-Tracking:** Trage ein, was du trinkst, und sieh deinen Fortschritt zum Tagesziel.
- **Schritt-Tracking:** Die Schritte kommen aus Apple Health (iOS) oder Google Fit (Android, siehe [Status](#status-und-einschränkungen)).
- **Persönliche Tagesziele:** Das Wasserziel liegt bei 30 ml pro kg Körpergewicht plus einem Zuschlag für dein Aktivitätsniveau. Das Schrittziel beginnt bei 5.000 Schritten plus einem Zuschlag für dein Aktivitätsniveau.
- **Virtuelles Haustier:** Wähle eines von fünf Haustieren (Biber, Frosch, Koala, Pinguin, Schwein). Es wird mit der Zeit hungrig, also musst du es füttern und streicheln.
- **Tracktaler und Shop:** Wer seine Ziele erreicht, verdient Tracktaler. Damit kaufst du Futter und mehr als 20 Accessoires (Hüte, Brillen, Ketten). Der Shop wird täglich aktualisiert.
- **Statistik:** Diagramme für deinen Wasserkonsum (letzte Woche) und deine Schritte (letztes Jahr).
- **Avatar-Editor und Profil:** Gestalte deinen eigenen Avatar und lege Alter, Gewicht, Größe und Aktivitätsniveau fest.
- **Erinnerungen und Einstellungen:** eine tägliche Erinnerungszeit, automatisches Schritt-Tracking sowie Schalter für Vibration und Ton.
- **Konten:** Registrierung, Login und Passwort-Zurücksetzen über Firebase Authentication. Deine Daten werden lokal gespeichert und mit Cloud Firestore synchronisiert.

## Screenshots

<p align="center">
  <img src="docs/images/screenshot-home.png" alt="Startseite" width="200">
  <img src="docs/images/screenshot-overview.png" alt="Übersicht mit Shop" width="200">
  <img src="docs/images/screenshot-pet.png" alt="Haustier" width="200">
  <img src="docs/images/screenshot-pet-accessory.png" alt="Haustier mit Bauhelm" width="200">
</p>
<p align="center">
  <img src="docs/images/screenshot-statistics.png" alt="Statistik" width="200">
  <img src="docs/images/screenshot-profile.png" alt="Profil" width="200">
  <img src="docs/images/screenshot-avatar.png" alt="Avatar-Editor" width="200">
  <img src="docs/images/screenshot-settings.png" alt="Einstellungen" width="200">
</p>

Die fünf Haustiere:

<p align="center">
  <img src="docs/images/pet-beaver.png" alt="Biber" width="110">
  <img src="docs/images/pet-frog.png" alt="Frosch" width="110">
  <img src="docs/images/pet-koala.png" alt="Koala" width="110">
  <img src="docs/images/pet-penguin.png" alt="Pinguin" width="110">
  <img src="docs/images/pet-pig.png" alt="Schwein" width="110">
</p>

## Hintergrund

TRACKPET entstand zwischen November 2023 und Februar 2024 als semesterbegleitende Arbeit im Kurs „Human-Computer Interaction“ (Ingenieurpsychologie, 5. Semester, Wintersemester 2023/24) an der Hochschule Furtwangen. Im Fokus standen ein einfaches, klares Design mit intuitiver Bedienung und die Einbindung von Gamification.

Erstellt von Robin Mayer. Das Poster gibt es auch als [PDF](docs/trackpet-poster.pdf).

## Technik

- [Flutter](https://flutter.dev/) und Dart
- [Firebase](https://firebase.google.com/) Authentication und Cloud Firestore
- Lokale Speicherung mit [Hive](https://pub.dev/packages/hive) und [sqflite](https://pub.dev/packages/sqflite)
- [health](https://pub.dev/packages/health) für Apple Health und Google Fit
- [fl_chart](https://pub.dev/packages/fl_chart) für die Statistik, [GetX](https://pub.dev/packages/get), [fluttermoji](https://pub.dev/packages/fluttermoji) für den Avatar-Editor, [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) für Erinnerungen
- Alle Grafiken sind von Hand gezeichnete Vektorgrafiken (SVG)

## Status und Einschränkungen

- Das ist ein **Hochschul-Prototyp**, kein fertiges Produkt. Es gibt keine automatisierten Tests.
- Entwickelt und getestet wurde auf dem **iPhone (iOS-Simulator)**. Flutter würde andere Plattformen erlauben, aber **Android wurde nie getestet**. Die Ordner `macos`, `windows`, `linux` und `web` sind nur das Standard-Gerüst von Flutter und werden nicht unterstützt (Firebase ist dafür nicht eingerichtet, und das Health-Plugin zielt auf Mobilgeräte).
- Die pubspec.lock legt Paketversionen von 2023/2024 fest. Mit einer deutlich neueren Flutter-Version brauchen manche Pakete (zum Beispiel `health` oder `flutter_local_notifications`) eventuell Updates. Mit einer aktuellen Flutter-Version wurde dieses Repository nicht neu gebaut.
- Der KI-Fitnesstrainer **„C.U.R.T.“** war geplant, ist aber nicht umgesetzt. Die Seite zeigt nur die Oberfläche.
- Die Seiten „Terms & Conditions“, „Privacy Policy“ und „Credits“ in den Einstellungen sind leere Platzhalter.
- Die Oberfläche ist nur auf Deutsch verfügbar.
- **Die Firebase-Konfiguration ist nicht enthalten.** Du brauchst ein eigenes Firebase-Projekt (siehe unten). Ohne startet die App nicht.

## Loslegen

### Was du brauchst

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Stable-Kanal, Dart 3.1 oder neuer)
- Für iOS: einen Mac mit Xcode und [CocoaPods](https://cocoapods.org/). Für HealthKit auf einem echten Gerät brauchst du außerdem einen Apple-Entwickler-Account.
- Für Android: Android Studio mit dem Android SDK
- Ein kostenloses [Firebase](https://console.firebase.google.com/)-Konto und Node.js (für die Firebase CLI)

### 1. Code holen und Pakete installieren

```bash
git clone https://github.com/robnmayr/trackpet.git
cd trackpet
flutter pub get
```

### 2. Eigenes Firebase-Projekt anlegen

1. Lege in der [Firebase-Konsole](https://console.firebase.google.com/) ein Projekt an.
2. Aktiviere unter **Build → Authentication** die Anmeldemethode **E-Mail/Passwort**.
3. Erstelle unter **Build → Firestore Database** eine Datenbank.
4. Setze diese Sicherheitsregeln. Sie erlauben jedem Nutzer nur den Zugriff auf sein eigenes Dokument, das die App als `users/<E-Mail>` ablegt. Sie sind ein Ausgangspunkt und wurden nicht geprüft:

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

5. Installiere die Firebase-Werkzeuge und verbinde die App mit deinem Projekt:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --ios-bundle-id=DEINE.BUNDLE.ID --android-package-name=com.petrack.petrack
```

`DEINE.BUNDLE.ID` muss eine für dich eindeutige Bundle-ID sein, zum Beispiel `com.deinname.trackpet`. Der Befehl überschreibt den Platzhalter `lib/firebase_options.dart` und erzeugt `android/app/google-services.json` und `ios/Runner/GoogleService-Info.plist`. Git ignoriert diese Dateien mit Absicht. Veröffentliche sie nicht mit echten Schlüsseln.

### 3. iOS einrichten

1. Führe `cd ios && pod install && cd ..` aus und öffne danach `ios/Runner.xcworkspace` in Xcode.
2. Wähle unter **Runner → Signing & Capabilities** dein Team und setze dieselbe Bundle-ID wie oben (im Repository steht noch die Bundle-ID des Autors).
3. Stelle sicher, dass die Capability **HealthKit** aktiviert ist.

### 4. App starten

```bash
flutter run
```

Wähle auf Nachfrage ein Gerät aus. Beim ersten Start fragt die App nach der Erlaubnis, deine Schritte zu lesen und Benachrichtigungen zu senden. Der iOS-Simulator hat keine echten Schrittdaten, nutze für das Schritt-Tracking also ein echtes iPhone.

### Was nicht im Repository liegt und wie du es wiederherstellst

| Fehlt | So erzeugst du es neu |
|---|---|
| `build/`, `.dart_tool/`, `.flutter-plugins*`, generierte Plugin-Dateien | `flutter pub get`, `flutter run` oder `flutter build` |
| `ios/Pods/` | `cd ios && pod install` (macht auch `flutter run`) |
| `android/local.properties`, `gradlew` und der Gradle Wrapper | werden beim ersten Build von den Flutter-Werkzeugen erzeugt |
| `lib/firebase_options.dart` (echte Schlüssel), `google-services.json`, `GoogleService-Info.plist` | `flutterfire configure` (Schritt 2 oben) |

## Projektstruktur

```
lib/            App-Quellcode: Seiten, Widgets, Datenbank, Firebase-Dienste, Algorithmen
assets/         SVG-Grafiken: Haustiere, Accessoires, Futter, Icons, Münze
docs/           Screenshots, Logo, Poster
android/ ios/   Plattform-Projekte
```

## Lizenz

- Der **Quellcode** steht unter der [MIT-Lizenz](LICENSE).
- Die **Grafiken und das Artwork** (alles in `assets/` und `docs/`) sind **alle Rechte vorbehalten**, siehe [LICENSE-ASSETS.md](LICENSE-ASSETS.md).
- Drittanbieter-Pakete behalten ihre eigenen Lizenzen. Die Schrift Nunito wird zur Laufzeit über das Paket `google_fonts` geladen. Der Avatar-Editor nutzt das Paket `fluttermoji`.
