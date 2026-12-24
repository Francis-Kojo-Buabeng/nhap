import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';

/// Clinicians and their monthly shifts. Reads saved data first.
abstract interface class RosterRepository {
  /// Returns the clinicians at a facility.
  ///
  /// Throws a `DataUnavailableException` if nothing is saved and the server
  /// cannot be reached.
  Future<List<Clinician>> getClinicians(String facilityId);

  /// Finds clinicians at any facility by name, role, specialty or department.
  ///
  /// Firestore cannot search inside text, so this matches on the device, using
  /// saved clinicians first. Returns at most [limit].
  ///
  /// Throws a `DataUnavailableException` if nothing is saved and the server
  /// cannot be reached.
  Future<List<Clinician>> searchClinicians(String query, {int limit = 20});

  /// Returns one clinician, or null if the ID is unknown.
  ///
  /// Throws a `DataUnavailableException` if nothing is saved and the server
  /// cannot be reached.
  Future<Clinician?> getClinician(String clinicianId);

  /// Returns the roster for [monthKey] ("yyyy-MM").
  ///
  /// Null means the roster is not published yet. It does not mean that no
  /// doctor is on duty. Throws a `DataUnavailableException` when the app cannot
  /// tell, because nothing is saved and the server cannot be reached.
  Future<MonthShiftRoster?> getRoster(String clinicianId, String monthKey);
}
