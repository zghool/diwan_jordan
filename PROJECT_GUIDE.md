# Diwan Jordan project guide

This document is the starting point for developers and coding agents working in this repository. Read it before changing app behavior, Firebase data, navigation, or deployment configuration.

## What the app does

Diwan Jordan is an Arabic, right-to-left Flutter app for browsing Jordanian diwan halls and local service providers, and for publishing events associated with a hall.

- Guests choose a governorate and subregion, browse halls and events in that subregion, open hall details, and view a hall's map location. Hall details can open the location in Google Maps.
- Guests can browse the service catalog, filter providers by service and current subregion, and call a provider from the app.
- A main admin can add, edit, and delete halls; manage service provider records; and create or manage subadmin accounts associated with halls.
- A subadmin manages events for their assigned hall, including starting an event and finishing an active event.
- Firebase Cloud Messaging notifications are sent for newly created events to guest installations associated with that event's subregion.

The app is currently Android-configured. Its Android application ID is `nshmy.jo`; the Android Gradle namespace is `jo.diwan.diwan_jordan`.

## Start here when making a change

| Change | Main files |
| --- | --- |
| Add or change a screen/URL | `lib/core/router/app_router.dart`, then the screen in `lib/features/` |
| Change guest home, region choice, halls, hall details, or service directory | `lib/features/guest/` |
| Change main-admin hall or provider workflows | `lib/features/admin_main/` |
| Change subadmin event workflow | `lib/features/admin_sub/` and `lib/data/event_store_provider.dart` |
| Change login, account restore, or roles | `lib/features/auth/auth_screen.dart`, `lib/data/repositories/firebase/firebase_auth_repository.dart`, `lib/data/models/app_user.dart` |
| Change Firestore model fields | Matching model in `lib/data/models/`, Firebase repository in `lib/data/repositories/firebase/`, and `firestore.rules` if access or validation changes |
| Change Firestore reads/writes or switch backend | Repository interface in `lib/data/repositories/`, its Firebase implementation, and wiring in `lib/data/providers.dart` |
| Change map selection or display | `lib/core/widgets/hall_map_widget.dart`, `lib/features/admin_main/add_hall_screen.dart`, and `lib/features/guest/hall_details_screen.dart` |
| Change service categories | `lib/features/guest/service_catalog.dart` and provider form/directory screens |
| Change event notifications or hall deletion cleanup | `functions/src/index.ts` |
| Change colors, typography, or Arabic localization | `lib/core/theme/`, `lib/core/localization/`, and affected screen copy |
| Change Android Maps key wiring | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`; local key belongs in `android/local.properties` or the `MAPS_API_KEY` environment variable |

## App structure and data flow

```text
lib/main.dart
  -> ProviderScope + MaterialApp.router
  -> lib/core/router/app_router.dart
  -> lib/features/<area>/<screen>.dart
  -> Riverpod providers in lib/data/providers.dart
  -> repository interfaces in lib/data/repositories/
  -> Firebase implementations in lib/data/repositories/firebase/
  -> Firebase Auth / Cloud Firestore / Cloud Messaging
```

Screens should use Riverpod providers and repository interfaces rather than calling Firestore directly. Firebase repository implementations own the collection names, query filters, serialization boundaries, and writes. Fake repositories and seed fixtures are under `lib/data/fake/` and `lib/data/repositories/fake/`.

`lib/data/providers.dart` is the dependency wiring and shared app state entry point. `currentUserProvider` holds the loaded app profile; `workersProvider`, `governoratesProvider`, `subRegionsProvider`, and the hall providers load data. Event state and loading/error flags live in `lib/data/event_store_provider.dart`.

## Navigation map

Routes are declared in `lib/core/router/app_router.dart`.

| Route | Purpose |
| --- | --- |
| `/` | Welcome or guest home when a locally saved guest region exists |
| `/login` and `/auth` | Staff sign-in |
| `/guest` | Select a governorate |
| `/guest/regions/:govId` | Select a subregion |
| `/guest/home/:govId/:subId` | Guest home for a subregion |
| `/guest/regions/:govId/:subId` | Browse halls in a subregion |
| `/guest/halls/:hallId` | Hall details and location map |
| `/guest/services/:govId/:subId` | Service directory scoped to a subregion |
| `/admin/main` | Main-admin home and hall management |
| `/admin/main/add-hall` | Add a hall and optionally its subadmin |
| `/admin/main/halls/:hallId/edit` | Edit a hall |
| `/admin/main/workers` | Manage service providers |
| `/admin/main/workers/add` | Add a service provider |
| `/admin/main/workers/:workerId/edit` | Edit a service provider |
| `/admin/sub` | Subadmin home and assigned-hall events |
| `/admin/sub/create-event` | Create an event for the assigned hall |
| `/events` and `/events/:eventId` | General event listing and details |

Prefer `context.push` for a screen users should be able to return from, and `context.go` when intentionally replacing the current navigation destination. Keep route path changes in sync with every `context.go` and `context.push` reference.

## User roles and authorization

`UserRole` in `lib/data/models/app_user.dart` defines `mainAdmin`, `subAdmin`, and `guest`. Staff sign-in uses Firebase Authentication email/password; the entered username is mapped to `<username>@nashmy-jo.firebaseapp.com`. Staff must also have a matching `users/{uid}` Firestore profile whose role determines the destination.

The main admin is created in Firebase Authentication, then gets a `users/{uid}` profile with `role: mainAdmin`, `username`, and `hallId: null`. Subadmin accounts are created using a secondary Firebase app instance so creating them does not sign out the main admin. The subadmin profile stores `role: subAdmin` and its assigned `hallId`.

Firestore rules are the actual data authorization boundary; hiding or disabling a screen is not sufficient. Current rules allow public reads of region, hall, event, and worker records; main-admin writes to halls, region records, and workers; and event writes by the main admin or the subadmin assigned to that event's hall. User profile rules allow self-read, main-admin management, and limited self-updates for guest region/notification fields. Review `firestore.rules` whenever adding a data operation.

## Firestore collections

Document IDs are normally copied into the model's `id` field by the repository when reading.

| Collection | Main fields | Used for |
| --- | --- | --- |
| `governorates/{id}` | `id`, `nameAr` | Guest/admin region selection |
| `subRegions/{id}` | `id`, `governorateId`, `nameAr` | Region selection and filtering |
| `halls/{id}` | `id`, `nameAr`, `governorateId`, `subRegionId`, `address`, `lat`, `lng`, `sizeSqm`, `capacity`, `subAdminId`, `phone`, `email`, optional `imageUrl` | Hall directory, map, admin CRUD, subadmin association |
| `users/{uid}` | `id`, `role`, `username`, optional `hallId`, region fields and FCM installation/token fields | Staff profiles and guest notification/region registration |
| `events/{id}` | `id`, `hallId`, `type`, `startAt`, `endAt`, `isActive`, `createdBy`, optional `notes` and `title`, region IDs used by notification dispatch | Event listings, hall filtering, notification routing |
| `workers/{id}` | `id`, `name`, `phone`, `birthday`, `serviceId`, `governorateId`, `subRegionId` | Provider management and guest directory |

Dates in events are written by the Firebase event repository as Firestore `Timestamp` values and converted back to ISO strings before `DiwanEvent.fromMap`. Provider birthdays are currently serialized as ISO-8601 strings. Hall coordinates are numeric latitude and longitude values.

## Feature details

### Guests

- The guest region preference repository is currently Android-local (`AndroidGuestRegionPreferencesRepository`). Region selection is saved on device.
- Notification registration can create/use Firebase anonymous authentication for a guest and stores the selected region and FCM installation information in that user's profile.
- Guest home shows halls in the chosen subregion and active events that end after now and start no later than six hours from now. Hall details provide the complete hall information and location.
- Provider categories are a static catalog in `lib/features/guest/service_catalog.dart`; individual provider records are stored in Firestore.

### Halls and maps

- `HallMapWidget` is shared by admin location selection and guest location display.
- Admin map selection uses a movable Google map with a centered pin; the chosen camera target is saved as `lat`/`lng`. The initial map center is Ajloun, Jordan, at zoom 16.
- Guest map display uses saved coordinates. Google Maps external navigation is launched from hall details.
- Android reads `MAPS_API_KEY` from `android/local.properties`, falling back to the environment. Do not commit the key. Configure API restrictions in Google Cloud for the Android package and signing certificate.

### Admin hall deletion

The Flutter hall repository deletes related event documents, the linked Firestore user profile, and then the hall document. The `cleanupDeletedHall` Cloud Function is the server-side `halls/{hallId}` delete trigger that also deletes the linked Firebase Authentication user. Keep both paths in mind when changing deletion behavior; the callable client path cannot directly delete an Auth account.

### Notifications

`lib/data/services/notification_service.dart` handles permission/setup, token or installation registration, foreground display, and opening an event from a notification. `functions/src/index.ts` handles `notifyRegionOnEventCreated` and `cleanupDeletedHall`, both in `me-central1`. Notification delivery uses guest region data stored on `users` documents. Firestore rules must permit the intended client registration fields.

## Setup and common commands

Flutter/Dart constraints are defined in `pubspec.yaml` (Dart SDK `^3.11.4`). `google_maps_flutter` is pinned to a compatible 2.x constraint there.

```powershell
flutter pub get
flutter run
```

Set the Android Maps API key in `android/local.properties`:

```properties
MAPS_API_KEY=your_key_here
```

The file should retain any existing `sdk.dir` setting. A build pipeline can provide `MAPS_API_KEY` as an environment variable instead.

Firebase CLI commands should be run from the repository root. `firebase.json` builds the functions from the `functions` directory before deployment.

```powershell
firebase deploy --only firestore:rules --project nashmy-jo
firebase deploy --only functions:cleanupDeletedHall --project nashmy-jo
firebase deploy --only functions --project nashmy-jo
```

Cloud Functions use Node.js 22 as declared in `functions/package.json`. Install the functions dependencies from that directory before deployment if the local `functions/node_modules` is absent:

```powershell
Set-Location functions
npm install
npm run build
Set-Location ..
```

First-time 2nd gen/Eventarc deployments may need a few minutes for service-agent permissions to propagate. If deployment reports permission denied while using the Eventarc Service Agent, check the Google Cloud project's Google-provided IAM role grants for `service-PROJECT_NUMBER@gcp-sa-eventarc.iam.gserviceaccount.com` and `roles/eventarc.serviceAgent`.

## Editing conventions

1. Find the route, screen, provider, repository, model, and rules involved before editing. Keep data access in repositories.
2. When changing a model field, update `fromMap` and `toMap`, relevant Firestore repository logic, rules, and this collection reference.
3. When changing a route, update the route declaration and all call sites. Check back navigation and role-specific destinations.
4. When changing deletion behavior, check both Flutter repository deletes and Cloud Function triggers.
5. Keep user-facing copy Arabic and right-to-left, matching existing theme and localization conventions.
6. Do not add credentials or secret keys to source control. The Android Firebase client config is `android/app/google-services.json`; it is Firebase client configuration, while Firestore rules and API restrictions still govern access.
7. Check `git diff` before finishing so unrelated generated files such as `functions/node_modules/` or `functions/lib/` are not accidentally included.

## Known implementation boundaries

- `service_catalog.dart` categories are static rather than admin-managed Firestore data.
- Guest region preference storage is Android-specific at present.
- Fake data under `lib/data/fake/` is also used as initial seed data for an empty Firestore collection after a successful main-admin sign-in. Seeding only fills collections that are empty; it does not merge missing documents into nonempty collections.
- Google Maps requires a valid enabled Maps SDK/API key and working billing/API restrictions in the Google Cloud project.
- `test/widget_test.dart` is the Flutter test entry point; update or add tests when behavior changes and test coverage is requested.
