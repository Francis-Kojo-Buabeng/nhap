import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/features/booking/roster_guard.dart';

import '../../support/fakes.dart';

ClinicianMonth _month(
  String id,
  Map<String, ShiftCode> codes, {
  String key = '2026-12',
}) => ClinicianMonth(
  clinicianId: id,
  monthKey: key,
  roster: MonthShiftRoster(
    clinicianId: id,
    monthKey: key,
    dailyCodes: codes,
    updatedAt: testDate,
  ),
);

const _unpublished = ClinicianMonth(clinicianId: 'new', monthKey: '2026-12');
const _unreadable = ClinicianMonth(
  clinicianId: 'lost',
  monthKey: '2026-12',
  isUnreadable: true,
);

final _fourth = DateTime.utc(2026, 12, 4);

DutyAnswer _check(List<ClinicianMonth> months) =>
    RosterGuard(months).check(months.map((m) => m.clinicianId), _fourth);

void main() {
  group('one clinician', () {
    const answers = {
      ShiftCode.wholeDay: DutyAnswer.available,
      ShiftCode.morning: DutyAnswer.available,
      ShiftCode.afternoon: DutyAnswer.available,
      ShiftCode.night: DutyAnswer.nightOnly,
      ShiftCode.dayOff: DutyAnswer.noOneOnDuty,
      ShiftCode.holiday: DutyAnswer.noOneOnDuty,
      ShiftCode.leave: DutyAnswer.noOneOnDuty,
      ShiftCode.notAvailable: DutyAnswer.noOneOnDuty,
    };
    test('every shift code has an answer', () {
      expect(answers.keys, unorderedEquals(ShiftCode.values));
    });
    for (final MapEntry(key: code, value: answer) in answers.entries) {
      test('${code.wireValue} is ${answer.name}', () {
        expect(
          _check([
            _month('a', {'04': code}),
          ]),
          answer,
        );
      });
    }

    test('a missing day is unknown, not off', () {
      expect(
        _check([
          _month('a', {'05': ShiftCode.wholeDay}),
        ]),
        DutyAnswer.unknown,
      );
    });

    test('a missing month is not published, not off', () {
      expect(_check([_unpublished]), DutyAnswer.notPublished);
    });

    test('a roster that cannot be read is unknown', () {
      expect(_check([_unreadable]), DutyAnswer.unknown);
    });

    test('a month that was never asked for is unknown', () {
      final guard = RosterGuard([
        _month('a', {'04': ShiftCode.wholeDay}),
      ]);
      expect(guard.check(['a'], DateTime.utc(2027, 1, 4)), DutyAnswer.unknown);
      expect(guard.check(['b'], _fourth), DutyAnswer.unknown);
    });

    test('a roster saved under the wrong month is unknown', () {
      final wrong = ClinicianMonth(
        clinicianId: 'a',
        monthKey: '2026-12',
        roster: _month('a', {'04': ShiftCode.wholeDay}, key: '2026-11').roster,
      );
      expect(_check([wrong]), DutyAnswer.unknown);
    });
  });

  group('a department', () {
    final off = _month('off', {'04': ShiftCode.dayOff});
    final night = _month('night', {'04': ShiftCode.night});
    final day = _month('day', {'04': ShiftCode.morning});

    test('one person in the daytime is enough', () {
      expect(
        _check([off, night, _unpublished, _unreadable, day]),
        DutyAnswer.available,
      );
    });

    test('says "no one" only when every roster is known', () {
      expect(_check([off, off]), DutyAnswer.noOneOnDuty);
      expect(_check([off, _unpublished]), DutyAnswer.notPublished);
      expect(_check([off, _unreadable]), DutyAnswer.unknown);
      expect(_check([_unpublished, _unreadable]), DutyAnswer.unknown);
    });

    test('night staff do not make a day bookable', () {
      expect(_check([off, night]), DutyAnswer.nightOnly);
      expect(_check([night, _unpublished]), DutyAnswer.notPublished);
    });
  });

  test('only "available" can be booked', () {
    expect(DutyAnswer.values.where((answer) => answer.canBook), [
      DutyAnswer.available,
    ]);
  });

  test('no zero-physician day in the seed can be booked', () {
    final seed =
        (jsonDecode(File('test/fixtures/seed_rosters.json').readAsStringSync())
                as List)
            .cast<Map<String, dynamic>>();
    final codes = <(String, String), List<String>>{}; // As written in the seed.
    final groups = <String, List<String>>{}; // Each clinician and department.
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
    final guard = RosterGuard([
      for (final MapEntry(key: (id, month), value: days) in codes.entries)
        _month(id, key: month, {
          for (final (index, code) in days.indexed)
            '${index + 1}'.padLeft(2, '0'): ShiftCode.values.firstWhere(
              (value) => value.wireValue == code,
            ),
        }),
    ]);

    var zeroDays = 0;
    for (final MapEntry(key: name, value: ids) in groups.entries) {
      for (final month in {for (final (_, month) in codes.keys) month}) {
        final [year, number] = month.split('-').map(int.parse).toList();
        final length = DateTime.utc(year, number + 1, 0).day;
        for (var day = 1; day <= length; day++) {
          final onDuty = [for (final id in ids) codes[(id, month)]![day - 1]];
          final answer = guard.check(ids, DateTime.utc(year, number, day));
          final reason = '$name on $month-$day: $onDuty';
          expect(
            answer.canBook,
            onDuty.any({'WD', 'MS', 'AS'}.contains),
            reason: reason,
          );
          if (!onDuty.any({'WD', 'MS', 'AS', 'NS'}.contains)) {
            expect(answer, DutyAnswer.noOneOnDuty, reason: reason);
            zeroDays++;
          }
        }
      }
    }
    expect({for (final days in codes.values) ...days}, hasLength(8));
    expect(zeroDays, greaterThan(100));
  });
}
