/// Deletes a patient's account and everything they own.
///
/// This is separate from `AuthRepository` because it reaches into every
/// collection the patient can write to. Keeping that in one place means sign-in
/// does not have to know about bookings, chats or reviews.
abstract interface class AccountDeletionRepository {
  /// Permanently deletes the signed-in patient's data, then the account.
  ///
  /// Needs internet, and throws an `AuthException` when it fails. It is safe to
  /// run again if it stops halfway.
  ///
  /// Confirms who the person is first: with [password], or with the Google
  /// screen if [password] is null. Closing that screen deletes nothing and
  /// returns false. Returns true once everything is deleted.
  ///
  /// Deletes messages before their threads, then appointments, reviews, the
  /// profile and the sign-in account. Referrals are read-only for patients, so
  /// the admin script removes those.
  Future<bool> deleteAccount({String? password});
}
