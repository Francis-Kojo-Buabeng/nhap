import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';

/// Who is signed in, guests included. Null means nobody yet.
final currentUserProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

/// The part a screen needs to read services and doctors again after sign-in.
final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider).value?.uid,
);

/// Signs in as a guest when nobody is signed in, because the security rules
/// answer only signed-in people. Runs in the background: nothing waits for it.
///
/// Tries again when the internet comes back, or when a screen invalidates it.
final guestSignInProvider = FutureProvider<void>((ref) async {
  final isConnected = ref.watch(
    isConnectedProvider.select((connected) => connected.value ?? true),
  );
  final auth = ref.watch(authRepositoryProvider);
  // Wait for the saved sign-in first, so an account is never replaced.
  if (await auth.watchUser().first != null || !isConnected) return;
  try {
    await auth.signInAsGuest();
  } on AuthException {
    // The app works without it, on bundled and saved data.
  }
});

/// Runs [action] when the first guest sign-in finishes. The server refuses
/// everything asked before it, so whatever was asked at launch must ask again.
void onFirstSignIn(Ref ref, void Function() action) => ref.listen(
  currentUserProvider,
  (previous, next) {
    final wasSignedOut = previous?.hasValue == true && previous?.value == null;
    if (wasSignedOut && next.value != null) action();
  },
);
