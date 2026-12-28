import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/booking/booking_plan.dart';
import 'package:nhap/features/booking/roster_guard.dart';

import '../../support/fakes.dart';
import '../../support/seed_rosters.dart';

/// A Monday.
final _monday = DateTime.utc(2026, 12, 28);
final _dayBefore = DateTime.utc(2026, 12, 27, 12);

BookingPlan _plan(
  Map<String, ShiftCode?> staff, {
  List<ServiceSchedule>? schedules,
  DateTime? now,
}) => BookingPlan(
  guard: RosterGuard([
    for (final MapEntry(key: id, value: code) in staff.entries)
      ClinicianMonth(
        clinicianId: id,
        monthKey: '2026-12',
        roster: code == null
            ? null
            : MonthShiftRoster(
                clinicianId: id,
                monthKey: '2026-12',
                dailyCodes: {
                  for (var day = 1; day <= 31; day++)
                    '$day'.padLeft(2, '0'): code,
                },
                updatedAt: testDate,
              ),
      ),
  ]),
  clinicianIds: staff.keys.toList(),
  schedules:
      schedules ??
      [buildService('Clinic', startTime: '10:30', endTime: '13:15')],
  now: now ?? _dayBefore,
);

void main() {
  const h = 60;

  group('times', () {
    test('a whole day fills the clinic hours, and none runs over the end', () {
      expect(_plan({'a': ShiftCode.wholeDay}).timesOn(_monday), [
        10 * h + 30,
        11 * h,
        11 * h + 30,
        12 * h,
        12 * h + 30,
      ]);
    });

    test('mornings finish at noon, and afternoons start then', () {
      expect(_plan({'a': ShiftCode.morning}).timesOn(_monday), [
        10 * h + 30,
        11 * h,
        11 * h + 30,
      ]);
      expect(_plan({'a': ShiftCode.afternoon}).timesOn(_monday), [
        12 * h,
        12 * h + 30,
      ]);
    });

    test('a department covers a day between its people', () {
      expect(
        _plan({
          'a': ShiftCode.morning,
          'b': ShiftCode.afternoon,
          'c': ShiftCode.dayOff,
        }).timesOn(_monday),
        hasLength(5),
      );
    });

    test('times that have passed today are left out', () {
      final now = DateTime.utc(2026, 12, 28, 11);
      expect(_plan({'a': ShiftCode.wholeDay}, now: now).timesOn(_monday), [
        11 * h + 30,
        12 * h,
        12 * h + 30,
      ]);
      final tuesday = DateTime.utc(2026, 12, 29);
      expect(
        _plan({'a': ShiftCode.wholeDay}, now: tuesday).timesOn(_monday),
        isEmpty,
      );
    });

    test('nothing on a day with no clinic', () {
      expect(
        _plan({
          'a': ShiftCode.wholeDay,
        }).timesOn(_monday.add(const Duration(days: 1))),
        isEmpty,
      );
    });

    test('nothing when a morning doctor has only an afternoon clinic', () {
      final afternoon = [
        buildService('Clinic', startTime: '13:00', endTime: '16:00'),
      ];
      final plan = _plan({'a': ShiftCode.morning}, schedules: afternoon);
      expect(plan.timesOn(_monday), isEmpty);
      expect(plan.emptyReason([_monday]), EmptyMonth.noClinic);
    });
  });

  test('a time gives the clinic it belongs to, or nothing', () {
    final plan = _plan(
      {'a': ShiftCode.wholeDay},
      schedules: [
        buildService('Early', startTime: '08:00', endTime: '10:00'),
        buildService('Late', startTime: '14:00', endTime: '16:00'),
      ],
    );
    expect(plan.clinicAt(_monday, 9 * h)?.serviceName, 'Early');
    expect(plan.clinicAt(_monday, 14 * h)?.serviceName, 'Late');
    expect(plan.clinicAt(_monday, 12 * h), isNull);
    expect(plan.clinicAt(_monday, 9 * h + 10), isNull);
  });

  test('an empty month says why', () {
    EmptyMonth? reason(BookingPlan plan) => plan.emptyReason([_monday]);
    expect(reason(_plan({'a': ShiftCode.wholeDay})), isNull);
    expect(reason(_plan({'a': null})), EmptyMonth.notPublished);
    expect(
      reason(_plan({'a': ShiftCode.night, 'b': null})),
      EmptyMonth.notPublished,
    );
    expect(reason(_plan({'a': ShiftCode.night})), EmptyMonth.noClinic);
    final unread = BookingPlan(
      guard: RosterGuard(const []),
      clinicianIds: const ['a'],
      schedules: [buildService('Clinic')],
      now: _dayBefore,
    );
    expect(reason(unread), EmptyMonth.unknown);
    expect(unread.timesOn(_monday), isEmpty);
  });

  test('only daytime services that are running can be booked', () {
    bool can(String start, String end, [OperationalStatus? status]) =>
        isBookable(
          buildService(
            'x',
            startTime: start,
            endTime: end,
            operationalStatus: status ?? OperationalStatus.open,
          ),
        );
    expect(can('08:00', '17:00'), isTrue);
    expect(can('08:00', '17:00', OperationalStatus.limited), isTrue);
    expect(can('08:00', '17:00', OperationalStatus.closed), isFalse);
    expect(can('08:00', '17:00', OperationalStatus.equipmentDown), isFalse);
    expect(can('00:00', '24:00'), isFalse);
    expect(can('20:00', '06:00'), isFalse);
    expect(can('soon', '17:00'), isFalse);
  });

  test('no zero-physician day in the seed offers a time', () {
    final (:codes, :groups, :guard) = seedRosters();
    // A clinic every day, so only the roster can block a day.
    final everyDay = [
      for (var day = 1; day <= 7; day++) buildService('Clinic', dayOfWeek: day),
    ];
    var zeroDays = 0;
    var openDays = 0;
    for (final MapEntry(key: name, value: ids) in groups.entries) {
      final plan = BookingPlan(
        guard: guard,
        clinicianIds: ids,
        schedules: everyDay,
        now: DateTime.utc(2026),
      );
      for (final month in {for (final (_, month) in codes.keys) month}) {
        final [year, number] = month.split('-').map(int.parse).toList();
        for (var day = 1; day <= codes[(ids.first, month)]!.length; day++) {
          final onDuty = [for (final id in ids) codes[(id, month)]![day - 1]];
          final works = onDuty.any({'WD', 'MS', 'AS'}.contains);
          expect(
            plan.timesOn(DateTime.utc(year, number, day)).isNotEmpty,
            works,
            reason: '$name on $month-$day: $onDuty',
          );
          works ? openDays++ : zeroDays++;
        }
      }
    }
    expect(zeroDays, greaterThan(100));
    expect(openDays, greaterThan(100));
  });
}
