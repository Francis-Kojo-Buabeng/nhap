# NHAP Patient App

An offline-first mobile app for patients in Ghana: emergency help and hospital information that work without internet. It is a student prototype that re-engineers the patient side of the National Health Access Platform. All facility data is invented.

Built with Flutter, Riverpod and go_router, with Firebase on the Spark plan.

## Run it

You need Flutter 3.44.2, the version CI uses.

```
flutter pub get
flutter run
```

This uses only the data bundled in the app, so services, doctors and reviews do not load. To see them, start the local Firebase emulators (see below), [fill them with data](tools/seed/README.md), and run:

```
adb reverse tcp:8080 tcp:8080
adb reverse tcp:9099 tcp:9099
flutter run --dart-define=FIREBASE_EMULATOR_HOST=localhost
```

The `adb reverse` lines let an Android phone, real or virtual, reach the emulators on the laptop. Run them again each time you reconnect the phone. After a hospital's services and the doctors have loaded once, they also work offline.

## Check your work

CI runs these on every pull request, and all must pass:

```
dart format lib test
flutter analyze --fatal-infos
dart run custom_lint
flutter test
```

### Security rules

You need Node 22 or newer and Java 21 or newer. The tests use a local emulator and never touch a real Firebase project. The first run downloads the emulator.

```
npm --prefix firebase/emulator_tests ci
npm --prefix firebase/emulator_tests test
```

To start the Firestore and Auth emulators for the app, run `npm --prefix firebase/emulator_tests run emulators`.

## How the code is organised

| Folder | Holds | May depend on |
|---|---|---|
| `lib/domain/` | Models and repository interfaces | Dart only |
| `lib/data/` | Firestore, bundled-data and location implementations | `domain` |
| `lib/features/` | Screens and widgets | `domain`, `core` |
| `lib/core/` | Theme, router, shared helpers | `domain`, Flutter; the router also imports screens, and `repository_providers.dart` imports `data` |
| `firebase/` | Security rules, indexes and their tests | Not part of the app |

Screens never call Firebase directly. `test/architecture_test.dart` fails if `domain` or `features` break these rules.

## Contributing

1. Pick a task from the [build plan](docs/BUILD_PLAN.md) and follow [how to run a task](docs/tasks/CONTEXT.md).
2. Work on a branch, one task per branch, and open a pull request.
3. A second person reviews it before it is merged.

Project rules are in [CLAUDE.md](CLAUDE.md), and all other documents are listed in [docs/README.md](docs/README.md).
