import 'package:nhap/domain/models/user_profile.dart';

/// A way to sign in to an account.
enum SignInMethod { password, google }

/// The person signed in on this device.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.isGuest,
    this.email,
    this.signInMethods = const {},
  });

  final String uid;

  /// True for anonymous sign-in. Guests create no personal Firestore documents.
  final bool isGuest;

  /// Null for guests.
  final String? email;

  /// Empty for guests. Tells the delete-account screen how to confirm.
  final Set<SignInMethod> signInMethods;
}

/// Why an [AuthRepository] call failed.
enum AuthFailure {
  /// Ask the person to sign in to the existing account instead.
  emailAlreadyInUse,
  invalidCredentials,
  invalidEmail,
  weakPassword,
  tooManyRequests,
  networkUnavailable,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException: ${failure.name}';
}

/// Sign-in and the patient's own profile.
///
/// Sign-in methods and [deleteAccount] need internet and throw an
/// [AuthException] when they fail. Startup and SOS must never wait for them.
abstract interface class AuthRepository {
  /// The current user, or null when nobody is signed in.
  AuthUser? get currentUser;

  /// Emits the current user, then every change, including a guest becoming a
  /// registered patient.
  Stream<AuthUser?> watchUser();

  Future<AuthUser> signInAsGuest();

  Future<AuthUser> signIn({required String email, required String password});

  /// Creates an account and its `users` document.
  ///
  /// If a guest is signed in, their guest user is linked, so the uid stays the
  /// same. The ID token is then refreshed so the security rules stop seeing a
  /// guest. Pass the audio language saved on the device as [preferredLanguage].
  ///
  /// With [AuthFailure.emailAlreadyInUse], the guest stays signed in and
  /// nothing saved on the device is lost.
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    required String preferredLanguage,
    String? phoneNumber,
    String? nhisNumber,
  });

  /// Signs in with Google, creating the account and `users` document if needed.
  ///
  /// Returns null if the person closes the Google screen. If a guest is signed
  /// in and the Google account is new here, the guest is linked and the uid
  /// stays the same. If the Google account is already registered, this signs in
  /// to it instead; choices saved on the device are kept.
  ///
  /// Only the name and email are saved, never the Google photo. An existing
  /// profile is not overwritten. Pass the audio language saved on the device as
  /// [preferredLanguage]; it is used only for a new profile.
  ///
  /// With [AuthFailure.emailAlreadyInUse], the email has a password account, so
  /// ask the person to sign in with that password.
  Future<AuthUser?> signInWithGoogle({required String preferredLanguage});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Watches the profile, saved data first. Emits null if there is none.
  Stream<UserProfile?> watchProfile(String uid);

  /// Saves the whole profile without waiting for the server.
  ///
  /// Optional fields that are null are removed from the document. This does not
  /// change the sign-in email.
  Future<void> saveProfile(UserProfile profile);

  /// Permanently deletes the signed-in patient's data, then the account.
  ///
  /// Confirms who the person is first: with [password], or with the Google
  /// screen if [password] is null. Closing that screen deletes nothing and
  /// returns false. Returns true once everything is deleted.
  ///
  /// Deletes messages before their threads, then
  /// appointments, reviews and the profile. Referrals are read-only for
  /// patients, so the admin script removes those.
  Future<bool> deleteAccount({String? password});
}
