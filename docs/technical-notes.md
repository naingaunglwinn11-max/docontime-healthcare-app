# DocOnTime source and verification notes

## Architecture

Flutter screens manage navigation and collect appointment or account details. The Firebase Authentication SDK handles account methods, while Firestore SDK calls read and write appointment and profile data. Provider owns in-app reminder state, which the local test checks independently.

## Verification scope

Flutter 3.24.5 and Dart 3.5.4 produced a clean analyzer result, one passing notification test and a web bundle built with the included fictional configuration. No production project or patient records were used.

The checked-in example is a compilation fixture. Sign-in and Firestore rules require an isolated Firebase environment and fictional records. Native mobile builds and end-to-end appointments remain unverified.
