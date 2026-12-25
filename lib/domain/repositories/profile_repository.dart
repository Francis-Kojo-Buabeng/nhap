import 'package:nhap/domain/models/user_profile.dart';

/// The patient's own profile.
///
/// Signing in creates the first profile, so there is no create method here.
/// Guests have no profile.
abstract interface class ProfileRepository {
  /// Watches the profile, saved data first. Emits null if there is none.
  Stream<UserProfile?> watchProfile(String uid);

  /// Saves the whole profile without waiting for the server.
  ///
  /// Optional fields that are null are removed from the document. This does not
  /// change the sign-in email.
  Future<void> saveProfile(UserProfile profile);
}
