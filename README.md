# diwan_jordan

## Event notifications

Guest region selections use Firebase anonymous authentication so the FCM token
and selected subregion can be stored in `users/{uid}`. Enable the Anonymous
provider in Firebase Authentication before releasing this flow. Deploy the
Firestore rules and Cloud Function with `firebase deploy --only firestore:rules,functions`.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
