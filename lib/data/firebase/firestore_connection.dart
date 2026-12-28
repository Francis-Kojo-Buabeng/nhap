import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:nhap/data/firebase/firebase_options.dart';

/// Set with `--dart-define=FIREBASE_EMULATOR_HOST=localhost`. On an Android
/// emulator, the Firebase package turns localhost into the laptop's address.
const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
const _firestorePort = 8080; // Both ports are the same as in firebase.json.
const _authPort = 9099;

/// What the app uses from Firebase, ready to use.
typedef FirebaseServices = ({FirebaseFirestore firestore, FirebaseAuth auth});

/// Starts Firebase, with offline persistence on. This does not use the network.
///
/// Returns null when Firebase is not available, and the app then runs on its
/// bundled data. Do not await this before `runApp`.
Future<FirebaseServices?> openFirebase() async {
  const options = DefaultFirebaseOptions.currentPlatform;
  // A demo project exists only in the emulator, so do not look for it online.
  if (options.projectId.startsWith('demo-') && _emulatorHost.isEmpty) {
    return null;
  }
  try {
    await Firebase.initializeApp(options: options);
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    // Already the default on Android and iOS. Set here so it cannot be missed.
    firestore.settings = const Settings(persistenceEnabled: true);
    if (_emulatorHost.isNotEmpty) {
      firestore.useFirestoreEmulator(_emulatorHost, _firestorePort);
      await auth.useAuthEmulator(_emulatorHost, _authPort);
    }
    return (firestore: firestore, auth: auth);
  } on Object catch (error) {
    debugPrint('Firebase did not start: ${error.runtimeType}');
    return null;
  }
}
