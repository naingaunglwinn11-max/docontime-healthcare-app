# DocOnTime Healthcare Appointment Prototype

An HND Applied Programming and Design Principles project implemented in Flutter and Dart. The recovered screens use Firebase Authentication and Firestore for account and appointment workflows. Provider manages in-app notification state.

## Source included

- `lib/` contains the Flutter screens, navigation, data calls, and notification state.
- `web/` provides the web entry point.
- `test/` contains the notification state test.
- [firebase.example.json](firebase.example.json) contains fictitious values for compilation. The original Firebase configuration, data, and artwork are excluded. Built-in icons replace archived assets.

## Reproduce the checks

Use Flutter 3.24.5 and Dart 3.5.4.

```sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub --dart-define-from-file=firebase.example.json
```

## Verification and runtime scope

Static analysis reported no issues. The notification state test passed using a fictional reminder, and the web build completed with the included fictitious Firebase configuration.

The example configuration is a build fixture. Backend workflow tests require an isolated Firebase environment, appropriate rules, and fictional accounts and appointment records. Authentication against a backend, Firestore authorization, Android and iOS builds, and live appointment workflows remain unverified. This coursework prototype is suitable for demonstration with synthetic data.

## Technical walkthrough

![Architecture and verification diagram](docs/architecture.png)

[Read the implementation and verification notes](docs/technical-notes.md).

### Compiled sign-in screen

![DocOnTime sign-in screen with empty fields](docs/screenshots/sign-in.png)

The screenshot was captured from the verified web bundle with the bundled renderer served locally. It shows the empty sign-in form with fictional Firebase configuration and no authentication request.

## Coursework and portfolio edition

The prototype connects appointment screens to registration, sign-in and profile workflows. My implementation includes Dart screens and navigation, Firebase calls, and Provider-managed notification state. The complete academic report remains private because its historic screenshots and configuration have not been cleared for publication. The public build illustrates the interface using fictional configuration.

The [selected original report pages](docs/academic-report-excerpts.pdf) discuss manual and automated testing trade-offs and healthcare workflow design. These pages describe historical coursework. Current verification covers the web build and the included notification test.
