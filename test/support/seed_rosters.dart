import 'dart:convert';
import 'dart:io';

import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/features/booking/roster_guard.dart';

import 'fakes.dart';

/// The real seed rosters, from the copy that the seed tests keep up to date.
({
  /// The codes for each clinician and month, as written in the seed.
  Map<(String, String), List<String>> codes,

  /// The people in each clinician's own group, and in each department.
  Map<String, List<String>> groups,
  RosterGuard guard,
})
seedRosters() {
  final seed =
      (jsonDecode(File('test/fixtures/seed_rosters.json').readAsStringSync())
              as List)
          .cast<Map<String, dynamic>>();
  final codes = <(String, String), List<String>>{};
  final groups = <String, List<String>>{};
  for (final clinician in seed) {
    final id = clinician['id'] as String;
    groups['clinician $id'] = [id];
    final department =
        '${clinician['facilityId']}, ${clinician['departmentName']}';
    groups.putIfAbsent(department, () => []).add(id);
    (clinician['months'] as Map<String, dynamic>).forEach((month, days) {
      codes[(id, month)] = (days as String).split(' ');
    });
  }
  return (
    codes: codes,
    groups: groups,
    guard: RosterGuard([
      for (final MapEntry(key: (id, month), value: days) in codes.entries)
        ClinicianMonth(
          clinicianId: id,
          monthKey: month,
          roster: MonthShiftRoster(
            clinicianId: id,
            monthKey: month,
            dailyCodes: {
              for (final (index, code) in days.indexed)
                '${index + 1}'.padLeft(2, '0'): ShiftCode.values.firstWhere(
                  (value) => value.wireValue == code,
                ),
            },
            updatedAt: testDate,
          ),
        ),
    ]),
  );
}
