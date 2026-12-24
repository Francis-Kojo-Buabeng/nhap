import 'package:nhap/domain/models/referral.dart';

/// Referrals issued to the patient.
///
/// Read-only by design: patients cannot create or change referrals, so do not
/// add write methods here.
abstract interface class ReferralRepository {
  /// Watches the patient's latest [limit] referrals, newest first.
  ///
  /// Emits saved data first, so it works offline. Raise [limit] to load more.
  Stream<List<Referral>> watchReferrals(String patientUid, {int limit = 20});
}
