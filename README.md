# DocOnTime Healthcare Appointment Prototype

DocOnTime is an HND Applied Programming and Design Principles project implemented in Flutter and Dart. The source connects to Firebase Authentication and Cloud Firestore and models a healthcare appointment workflow with synthetic data as the intended portfolio test setup.

## Source review

- Email and password authentication, sign-up validation and navigation from sign-in to the dashboard.
- User profile documents and appointment records stored in Firestore. Several lists query by the current user's ID.
- Appointment creation, search, editing and cancellation, plus patient and billing views derived from appointment records.
- In-app notifications using Provider state and reusable appointment card widgets.

## Verification and status

Reviewed the Dart source and package manifest. The SDK constraint is Dart 3.5.4-compatible and the source pins its Firebase dependencies in the lockfile. The archived test directory is empty. The original Flutter SDK path is unavailable on this Mac, so analysis, build and emulator execution remain outstanding. No Firebase project was contacted.

The original configuration points at an existing Firebase project. Before using the app, regenerate project configuration for an isolated test app, use synthetic records, and verify Firebase security rules independently. Client-side filtering is insufficient to establish authorization. Check the declared logo path on case-sensitive filesystems and verify that the asset can be shared.
