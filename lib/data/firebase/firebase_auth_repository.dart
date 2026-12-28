import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';

/// Guest sign-in only. Task 8 adds accounts, and until then no screen calls the
/// methods that throw an [UnimplementedError].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth) {
    unawaited(_auth.then((auth) => _started = auth));
  }

  /// Null when Firebase could not start.
  final Future<FirebaseAuth?> _auth;
  FirebaseAuth? _started;

  /// Shared, so two calls at the same time cannot create two guests.
  Future<AuthUser>? _signingInAsGuest;

  @override
  AuthUser? get currentUser => _toUser(_started?.currentUser);

  @override
  Stream<AuthUser?> watchUser() async* {
    final auth = await _auth;
    if (auth == null) {
      yield null;
      return;
    }
    // Not authStateChanges: that one is silent when a guest gets an account.
    yield* auth.userChanges().map(_toUser);
  }

  @override
  Future<AuthUser> signInAsGuest() => _signingInAsGuest ??= () async {
    try {
      final auth = await _auth;
      if (auth == null) throw const AuthException(AuthFailure.unknown);
      final user = (await auth.signInAnonymously()).user;
      return _toUser(user) ?? (throw const AuthException(AuthFailure.unknown));
    } on FirebaseAuthException catch (error) {
      debugPrint('Guest sign-in failed: ${error.code}');
      throw AuthException(
        error.code == 'network-request-failed'
            ? AuthFailure.networkUnavailable
            : AuthFailure.unknown,
      );
    } finally {
      _signingInAsGuest = null;
    }
  }();

  static AuthUser? _toUser(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          isGuest: user.isAnonymous,
          email: user.email,
          signInMethods: {
            for (final info in user.providerData)
              ?switch (info.providerId) {
                'password' => SignInMethod.password,
                'google.com' => SignInMethod.google,
                _ => null,
              },
          },
        );

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      throw UnimplementedError('Task 8');

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    required String preferredLanguage,
    String? phoneNumber,
    String? nhisNumber,
  }) => throw UnimplementedError('Task 8');

  @override
  Future<AuthUser?> signInWithGoogle({required String preferredLanguage}) =>
      throw UnimplementedError('Task 8');

  @override
  Future<void> sendPasswordReset(String email) =>
      throw UnimplementedError('Task 8');

  @override
  Future<void> signOut() => throw UnimplementedError('Task 8');
}
