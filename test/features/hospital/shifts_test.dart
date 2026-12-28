import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/home/home_screen.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/shift_text.dart';

import '../../support/app.dart';
import '../../support/fakes.dart';

// Today is Monday 28 December 2026.
const _wd = ShiftCode.wholeDay;
const _of = ShiftCode.dayOff;

final _facilities = FakeFacilityRepository(
  facilities: [
    buildFacility(
      'KNUST',
      departments: const [
        FacilityDepartment(
          code: 'OPD',
          label: 'General outpatient',
          iconKey: '',
        ),
        FacilityDepartment(code: 'EYE', label: 'Eye care', iconKey: 'eye'),
      ],
    ),
  ],
  services: const [],
  reviews: const [],
);

/// The same code on every day, except for [other].
Map<String, ShiftCode> _all(
  ShiftCode code, [
  Map<String, ShiftCode> other = const {},
]) => {
  for (var day = 1; day <= 31; day++) '$day'.padLeft(2, '0'): code,
  ...other,
};

FakeRosterRepository _roster() => FakeRosterRepository(
  clinicians: [
    buildClinician('Mark', fullName: 'Dr. John Mark'),
    buildClinician(
      'Esi',
      fullName: 'Dr. Esi Eshun',
      departmentName: 'General outpatient',
    ),
    buildClinician(
      'Comfort',
      fullName: 'Comfort Boateng',
      departmentName: 'General outpatient',
      acceptingTeleconsults: false,
    ),
  ],
  codesOf: {
    'Mark': _all(_of, {'30': _wd}),
    'Esi': _all(_wd, {'29': ShiftCode.night}),
    'Comfort': _all(_of),
  },
);

Future<void> _openHospital(
  WidgetTester tester,
  FakeRosterRepository roster,
) async {
  await pumpApp(
    tester,
    facilities: _facilities,
    position: kumasi,
    roster: roster,
  );
  final home = tester.element(find.byType(HomeScreen));
  unawaited(GoRouter.of(home).push(AppRoutes.hospital('KNUST')));
  await tester.pumpAndSettle();
  await tapOn(tester, find.text('Doctors', skipOffstage: false));
}

RosterGuard _guard(String id, Map<String, ShiftCode> codes) => RosterGuard([
  ClinicianMonth(
    clinicianId: id,
    monthKey: '2026-12',
    roster: MonthShiftRoster(
      clinicianId: id,
      monthKey: '2026-12',
      dailyCodes: codes,
      updatedAt: testDate,
    ),
  ),
]);

void main() {
  test('every shift code has plain words', () {
    for (final code in ShiftCode.values) {
      final (label, _) = dutyText(KnownShift(code));
      expect(label, contains('today'));
      expect(label, isNot(contains(code.wireValue)));
    }
    expect(dutyText(const UnpublishedShift()).$1, 'Roster not published yet');
    expect(dutyText(const UnknownShift()).$1, isNot(contains('Off')));
  });

  test('a week in words', () {
    List<DayShift> week(String codes) => [
      for (final code in codes.split(' '))
        switch (code) {
          '-' => const UnpublishedShift(),
          '?' => const UnknownShift(),
          _ => KnownShift(
            ShiftCode.values.firstWhere((value) => value.wireValue == code),
          ),
        },
    ];
    expect(
      weekSummary(week('WD MS AS NS OF HO LV')),
      'Mon to Wed on duty, Thu night',
    );
    expect(weekSummary(week('OF OF NA OF OF OF WD')), 'Sun on duty');
    expect(weekSummary(week('OF OF OF OF OF OF OF')), 'Off all week');
    expect(
      weekSummary(week('WD OF ? - - - -')),
      'Mon on duty, Wed not known, Thu to Sun not published yet',
    );
  });

  test('dates in words', () {
    DateTime december(int day) => DateTime.utc(2026, 12, day);
    expect(datesText([december(25)]), '25 December');
    expect(
      datesText([december(25), december(26), december(27)]),
      '25, 26 and 27 December',
    );
    expect(
      datesText([december(30), december(31), DateTime.utc(2027)]),
      '30 and 31 December, 1 January',
    );
    final week = weekOf(december(31));
    expect((week.first, week.last), (december(28), DateTime.utc(2027, 1, 3)));
    expect(rangeText(week.first, week.last), '28 December to 3 January');
    expect(rangeText(december(21), december(27)), '21 to 27 December');
  });

  test('the warning is only for days that are surely empty', () {
    final doctor = buildClinician('a');
    final nurse = buildClinician('a', fullName: 'Ama Osei');
    final days = daysFrom(DateTime.utc(2026, 12, 25), 3);
    final empty = _guard('a', {'25': _of, '26': _of, '27': _of});
    expect(
      noDutyWarning('Eye care', [doctor], days, empty),
      'No eye care doctor on 25, 26 and 27 December',
    );
    expect(
      noDutyWarning('Eye care', [nurse], days, empty),
      'No one on duty in eye care on 25, 26 and 27 December',
    );
    for (final guard in [
      _guard('a', {}), // Unknown.
      _guard('a', {'25': _wd, '26': ShiftCode.night, '27': _wd}),
      RosterGuard(const [
        ClinicianMonth(clinicianId: 'a', monthKey: '2026-12'),
      ]),
    ]) {
      expect(noDutyWarning('Eye care', [doctor], days, guard), isNull);
    }
  });

  testWidgets('people on duty come first, and a department can be picked', (
    tester,
  ) async {
    useTallPhone(tester);
    await _openHospital(tester, _roster());
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('On duty today'), lessThan(top('Dr. Esi Eshun')));
    expect(top('Dr. Esi Eshun'), lessThan(top('Off duty today')));
    expect(top('Off duty today'), lessThan(top('Dr. John Mark')));
    expect(find.text('Message'), findsNWidgets(2)); // Not for Comfort.
    await tapOn(tester, find.text('Eye care'));
    expect(find.text('Dr. Esi Eshun'), findsNothing);
    expect(find.text('Dr. John Mark'), findsOneWidget);
  });

  testWidgets('a missing roster is never shown as off duty', (tester) async {
    useTallPhone(tester);
    final roster = FakeRosterRepository(
      clinicians: [buildClinician('New'), buildClinician('Lost')],
      unreadable: {'Lost'},
    );
    await _openHospital(tester, roster);
    expect(find.text('Off duty today'), findsNothing);
    expect(find.text('Roster not published yet'), findsOneWidget);
    expect(find.text('Today\'s shift not known'), findsNWidgets(2));
  });

  testWidgets('with no doctors saved it says so, and Try again loads them', (
    tester,
  ) async {
    useTallPhone(tester);
    final roster = FakeRosterRepository();
    await _openHospital(tester, roster);
    expect(find.text('Doctors are not saved on this phone yet'), findsOne);
    expect(find.text('Month calendar'), findsNothing);
    roster
      ..clinicians = [buildClinician('Mark')]
      ..dailyCodes = _all(_wd);
    await tapOn(tester, find.text('Try again'));
    expect(find.text('Dr. Mark'), findsOneWidget);
    expect(find.text('Month calendar'), findsOneWidget);
  });

  testWidgets('a profile shows the week, and says who takes messages', (
    tester,
  ) async {
    useTallPhone(tester);
    await _openHospital(tester, _roster());
    await tapOn(tester, find.text('Dr. Esi Eshun'));
    expect(find.text('On duty today, whole day'), findsOneWidget);
    expect(find.textContaining('Mon on duty, Tue night, Wed'), findsOneWidget);
    expect(find.text('Message doctor'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Back'));
    await tapOn(tester, find.text('Comfort Boateng'));
    expect(find.text('Does not take messages in the app'), findsOneWidget);
    expect(find.text('Message doctor'), findsNothing);
    await tapOn(tester, find.text('Book a visit'));
    expect(find.textContaining('You cannot book'), findsOneWidget);
  });

  testWidgets('the calendar warns about days with nobody', (tester) async {
    useTallPhone(tester);
    await _openHospital(tester, _roster());
    await tapOn(tester, find.text('Month calendar'));
    expect(find.text('December 2026'), findsOneWidget);
    // Outpatient first, where someone is always on duty.
    expect(find.text('Dr. Eshun'), findsOneWidget);
    expect(find.textContaining('No general outpatient'), findsNothing);
    expect(find.text('None'), findsNothing);
    await tapOn(tester, find.text('Dr. Eshun'));
    await tapOn(tester, find.text('Dr. John Mark'));
    expect(find.text('No eye care doctor on 28, 29 and 31 December'), findsOne);
    expect(find.text('None'), findsNWidgets(30));
    expect(find.text('None: no doctor on duty', findRichText: true), findsOne);
    await tapOn(tester, find.text('Whole hospital'));
    expect(find.text('C. Boateng'), findsOneWidget);
    expect(find.text('Dr. Mark'), findsNWidgets(2)); // The button and the row.
    expect(find.text('None'), findsNWidgets(3));
  });

  testWidgets('department rosters cross into the next month', (tester) async {
    useTallPhone(tester);
    await _openHospital(tester, _roster());
    await tapOn(tester, find.text('Department rosters'));
    expect(find.text('KNUST, 28 December to 3 January'), findsOneWidget);
    expect(find.text('Su 3'), findsOneWidget);
    await tapOn(tester, find.text('Eye care'));
    expect(find.text('Dr. Mark'), findsOneWidget);
    expect(find.text('None'), findsNWidgets(6));
  });

  testWidgets('unreadable shifts offer Try again', (tester) async {
    useTallPhone(tester);
    final roster = _roster()..unreadable = {'Esi'};
    await _openHospital(tester, roster);
    await tapOn(tester, find.text('Department rosters'));
    expect(find.textContaining('Some shifts are not saved'), findsOneWidget);
    expect(find.text('?'), findsNWidgets(7));
    expect(find.text('None'), findsNothing);
    roster.unreadable = {};
    await tapOn(tester, find.text('Try again'));
    expect(find.textContaining('Some shifts are not saved'), findsNothing);
    expect(find.text('NS'), findsOneWidget);
  });

  testWidgets('every roster screen fits a small phone with large text', (
    tester,
  ) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    await _openHospital(tester, _roster());
    Future<void> scrollTo(String text) => tester.scrollUntilVisible(
      find.text(text),
      150,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await scrollTo('Dr. Esi Eshun');
    await expectAccessible(tester);
    await tapOn(tester, find.text('Dr. Esi Eshun'));
    await expectAccessible(tester);
    await scrollTo('Message doctor');
    await expectAccessible(tester);
    await tapOn(tester, find.byTooltip('Back'));
    await tapOn(tester, find.text('Month calendar'));
    await expectAccessible(tester);
    await scrollTo('Whole hospital');
    await tapOn(tester, find.text('Whole hospital'));
    await expectAccessible(tester);
    await scrollTo('Book a visit');
    await expectAccessible(tester);
    await tapOn(tester, find.byTooltip('Back'));
    await tapOn(tester, find.text('Department rosters'));
    await expectAccessible(tester);
    await scrollTo('Book a visit');
    await expectAccessible(tester);
    semantics.dispose();
  });
}
