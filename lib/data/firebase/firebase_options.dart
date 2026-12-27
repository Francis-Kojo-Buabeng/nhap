import 'package:firebase_core/firebase_core.dart';

/// Settings for the local emulator project. They are placeholders, not secrets.
///
/// Firebase reserves the "demo-" prefix for the emulator, so these can never
/// reach a real project. When the team creates its test project, replace this
/// file with `flutterfire configure --out=lib/data/firebase/firebase_options.dart`
/// and keep the class name.
abstract final class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'demo-key',
    // Firebase checks the shape of this ID, but the emulator ignores it.
    appId: '1:1234567890:android:0123456789abcdef',
    messagingSenderId: '1234567890',
    projectId: 'demo-nhap',
  );
}
