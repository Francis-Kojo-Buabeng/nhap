import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';
import 'package:nhap/features/home/home_screen.dart';

import '../../support/app.dart';
import '../../support/fakes.dart';

// Now is Monday 28 December 2026, 8:40 am.
const _wd = ShiftCode.wholeDay;
const _of = ShiftCode.dayOff;

Map<String, ShiftCode> _all(
  ShiftCode code, [
  Map<String, ShiftCode> other = const {},
]) => {
  for (var day = 1; day <= 31; day++) '$day'.padLeft(2, '0'): code,
  ...other,
};

const _opd = 'General outpatient';

final List<ServiceSchedule> _services = [
  for (var day = 1; day <= 5; day++) ...[
    buildService(
      'Clinic',
      departmentName: _opd,
      dayOfWeek: day,
      endTime: '10:00',
    ),
    buildService('Eye test', dayOfWeek: day),
  ],
  buildService(
    'Work medical',
    departmentName: _opd,
    dayOfWeek: 3,
    nhisCovered: false,
    estimatedCostGhs: 150,
  ),
  for (var day = 1; day <= 7; day++)
    buildService(
      'Emergency care',
      departmentName: 'Emergency',
      dayOfWeek: day,
      startTime: '00:00',
      endTime: '24:00',
    ),
];

FakeRosterRepository _roster({
  Map<String, Map<String, ShiftCode>>? codes,
  Set<String> unreadable = const {},
}) => FakeRosterRepository(
  clinicians: [
    buildClinician('Esi', fullName: 'Dr. Esi Eshun', departmentName: _opd),
    buildClinician('Kofi', fullName: 'Dr. Kofi Owusu', departmentName: _opd),
    buildClinician('Mark', fullName: 'Dr. John Mark'),
    buildClinician(
      'Ama',
      fullName: 'Dr. Ama Ofori',
      departmentName: 'Emergency',
    ),
  ],
  codesOf:
      codes ??
      {
        'Esi': _all(_wd, {'29': ShiftCode.night, '30': _of}),
        'Kofi': _all(_of, {'30': _wd}),
        'Mark': _all(_of, {'30': ShiftCode.morning}),
        'Ama': _all(_wd),
      },
  unreadable: unreadable,
);

/// Opens [route] over Home. Returns the links the app tries to open.
Future<List<String>> _open(
  WidgetTester tester,
  String route, {
  FakeRosterRepository? roster,
  List<ServiceSchedule>? services,
  bool hasServices = true,
  bool nhisAccredited = true,
  FakeAuthRepository? auth,
  FakeBookingRepository? booking,
  FakeSettingsRepository? settings,
  bool isConnected = true,
}) async {
  final links = await pumpApp(
    tester,
    facilities: FakeFacilityRepository(
      facilities: [
        buildFacility(
          'KNUST',
          nhisAccredited: nhisAccredited,
          departments: const [
            FacilityDepartment(code: 'OPD', label: _opd, iconKey: ''),
            FacilityDepartment(code: 'EYE', label: 'Eye care', iconKey: ''),
          ],
        ),
      ],
      services: hasServices ? services ?? _services : null,
      reviews: const [],
    ),
    position: kumasi,
    roster: roster ?? _roster(),
    auth: auth,
    booking: booking,
    settings: settings,
    isConnected: isConnected,
  );
  final home = tester.element(find.byType(HomeScreen));
  unawaited(GoRouter.of(home).push(route));
  await tester.pumpAndSettle();
  return links;
}

final _start = AppRoutes.bookAt('KNUST');
final _mark = AppRoutes.bookDate(
  'KNUST',
  department: 'Eye care',
  clinicianId: 'Mark',
);

final _confirmEsi = AppRoutes.bookConfirm(
  'KNUST',
  department: _opd,
  clinicianId: 'Esi',
  service: 'Clinic',
  day: '2026-12-31',
  minute: 9 * 60 + 30,
);

FakeAuthRepository _patient() =>
    FakeAuthRepository(user: const AuthUser(uid: 'ama', isGuest: false));

bool _isEnabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, label))
    .enabled;

void main() {
  testWidgets('books from the hospital to the sign-in gate', (tester) async {
    useTallPhone(tester);
    await _open(tester, AppRoutes.book);
    await tapOn(tester, find.text('KNUST').last);

    expect(find.text('Step 1 of 3: KNUST'), findsOneWidget);
    expect(find.text('On duty today'), findsWidgets);
    expect(find.text('Whole day'), findsWidgets);
    expect(find.text('Any available doctor'), findsOneWidget); // Not for one.
    expect(find.text('Open day and night. No booking needed.'), findsOneWidget);
    expect(find.text('Dr. Ama Ofori'), findsNothing); // Emergency.
    await tapOn(tester, find.text('Dr. Esi Eshun'));

    expect(find.text('Step 2 of 3: $_opd, Dr. Eshun'), findsOneWidget);
    expect(find.text('December 2026'), findsNothing); // Pick a service first.
    await tapOn(tester, find.textContaining('Clinic\n'));
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Mo 28'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Tu 29'), findsNothing); // Night.
    expect(find.widgetWithText(FilledButton, 'We 30'), findsNothing); // Off.
    expect(find.text('We 30'), findsOneWidget); // Crossed out.
    expect(find.text('8:30 am'), findsNothing); // Already passed today.
    expect(find.text('9:00 am'), findsOneWidget);
    await tapOn(tester, find.text('Th 31'));
    expect(_isEnabled(tester, 'Pick a time'), isFalse);
    await tapOn(tester, find.text('8:30 am'));
    await tapOn(tester, find.text('Review booking'));

    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('$_opd, Clinic'), findsOneWidget);
    expect(find.text('Dr. Esi Eshun'), findsOneWidget);
    expect(find.text('Thursday 31 December, 8:30 am'), findsOneWidget);
    expect(find.text('NHIS covered'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Headache');
    await tapOn(tester, find.text('Send request'));
    expect(find.textContaining('Accounts are not ready'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('Headache'), findsOneWidget); // Nothing typed is lost.
  });

  testWidgets('a service has its own days and cost', (tester) async {
    useTallPhone(tester);
    await _open(tester, _start);
    await tapOn(tester, find.text('Any available doctor'));
    await tapOn(tester, find.textContaining('Work medical'));
    // Only Wednesdays, when Dr. Owusu covers for Dr. Eshun.
    expect(find.widgetWithText(FilledButton, 'Mo 28'), findsNothing);
    await tapOn(tester, find.text('2:00 pm'));
    await tapOn(tester, find.text('Review booking'));
    expect(find.text('Any available doctor'), findsOneWidget);
    expect(find.text('Wednesday 30 December, 2:00 pm'), findsOneWidget);
    expect(find.textContaining('Not covered by NHIS'), findsOneWidget);
    expect(find.text('GH₵ 150'), findsOneWidget);
  });

  testWidgets('a hospital without NHIS never says "NHIS covered"', (
    tester,
  ) async {
    useTallPhone(tester);
    await _open(tester, _mark, nhisAccredited: false);
    await tapOn(tester, find.text('9:00 am'));
    await tapOn(tester, find.text('Review booking'));
    expect(find.textContaining('NHIS covered'), findsNothing);
    expect(find.text('GH₵ 20'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Back'));
    await tapOn(tester, find.byTooltip('Back'));
    unawaited(
      GoRouter.of(
        tester.element(find.byType(HomeScreen)),
      ).push(AppRoutes.hospital('KNUST')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('NHIS covered'), findsNothing);
    expect(find.textContaining('estimated cost GH₵ 20'), findsWidgets);
  });

  testWidgets('a doctor\'s profile opens their own days', (tester) async {
    useTallPhone(tester);
    await _open(tester, AppRoutes.doctor('Mark'));
    await tapOn(tester, find.text('Book a visit'));
    expect(find.text('Step 2 of 3: Eye care, Dr. Mark'), findsOneWidget);
    expect(find.text('What is the visit for?'), findsNothing); // Only one.
    expect(find.text('11:30 am'), findsOneWidget);
    expect(find.text('12:00 pm'), findsNothing); // A morning shift.
  });

  testWidgets('a month with no roster is not published, not empty', (
    tester,
  ) async {
    useTallPhone(tester);
    final links = await _open(tester, _mark, roster: _roster(codes: const {}));
    expect(find.text('Roster not published yet'), findsOneWidget);
    expect(find.text('Review booking'), findsNothing);
    await tapOn(tester, find.text('Call desk'));
    expect(links, ['tel:0300000011']);
    await tapOn(tester, find.text('Choose another month'));
    expect(find.text('January 2027'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Later month'));
    await tapOn(tester, find.byTooltip('Later month'));
    expect(find.text('March 2027'), findsOneWidget);
    expect(find.byTooltip('Later month'), findsNothing);
  });

  testWidgets('a roster that cannot be read is not "no doctor"', (
    tester,
  ) async {
    useTallPhone(tester);
    final roster = _roster(unreadable: {'Mark'});
    await _open(tester, _mark, roster: roster);
    expect(find.text('We could not check the roster'), findsOneWidget);
    roster.unreadable = {};
    await tapOn(tester, find.text('Try again'));
    expect(find.widgetWithText(FilledButton, 'We 30'), findsOneWidget);
  });

  testWidgets('a month with nobody on duty cannot be booked', (tester) async {
    useTallPhone(tester);
    await _open(tester, _mark, roster: _roster(codes: {'Mark': _all(_of)}));
    expect(find.text('No days to book this month'), findsOneWidget);
    expect(find.text('Time'), findsNothing);
  });

  testWidgets('confirm refuses a day with nobody on duty', (tester) async {
    useTallPhone(tester);
    await _open(
      tester,
      AppRoutes.bookConfirm(
        'KNUST',
        department: 'Eye care',
        clinicianId: 'Mark',
        service: 'Eye test',
        day: '2026-12-31',
        minute: 9 * 60,
      ),
    );
    expect(find.textContaining('can no longer be booked'), findsOneWidget);
    expect(find.text('Send request'), findsNothing);
    expect(find.text('Choose another time'), findsOneWidget);
  });

  testWidgets('a guest is stopped at Send', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    await _open(tester, _confirmEsi, booking: booking);
    await tapOn(tester, find.text('Send request'));
    expect(find.textContaining('Accounts are not ready'), findsOneWidget);
    expect(booking.sent, isEmpty);
  });

  testWidgets('asks for consent once, then sends the request', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    final settings = FakeSettingsRepository();
    await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: booking,
      settings: settings,
    );
    await tester.enterText(find.byType(TextField), 'Headache');
    await tapOn(tester, find.text('Send request'));
    expect(find.text('Your health information'), findsOneWidget);
    expect(booking.sent, isEmpty);
    await tapOn(tester, find.text('I agree'));

    expect(settings.consents, {'ama'});
    final sent = booking.sent.single;
    expect(sent.toMap(), {
      'bookingReference': 'NHAP-849213',
      'patientUid': 'ama',
      'facilityId': 'KNUST',
      'facilityName': 'KNUST',
      'clinicianId': 'Esi',
      'clinicianName': 'Dr. Esi Eshun',
      'departmentName': _opd,
      'serviceName': 'Clinic',
      'appointmentDate': '2026-12-31',
      'timeSlot': '09:30 AM - 10:00 AM',
      'reason': 'Headache',
      'nhisCovered': true,
      'estimatedCostGhs': 20,
      'status': 'PENDING',
    });
    expect(find.text('We are sending your request now.'), findsOneWidget);
    expect(find.text('Request sent'), findsNothing);

    booking.answer.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Reference NHAP-849213'), findsOneWidget);
    expect(find.text('Thursday 31 December, 9:30 am'), findsOneWidget);
    expect(find.textContaining('has not confirmed yet'), findsOneWidget);
    // Back goes Home, not to a form that would send it twice.
    await tapOn(tester, find.byTooltip('Back'));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Send request'), findsNothing);
  });

  testWidgets('someone who agreed before is not asked again', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: booking,
      settings: FakeSettingsRepository()..consents.add('ama'),
    );
    await tapOn(tester, find.text('Send request'));
    expect(find.text('Your health information'), findsNothing);
    expect(booking.sent, hasLength(1));
    expect(booking.sent.single.serviceName, 'Clinic');
  });

  testWidgets('"Not now", and Back, send and save nothing', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    // Someone else on this phone agreed. That does not count.
    final settings = FakeSettingsRepository()..consents.add('kofi');
    await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: booking,
      settings: settings,
    );
    await tapOn(tester, find.text('Send request'));
    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('Send request'), findsOneWidget);
    expect(_isEnabled(tester, 'Send request'), isTrue);
    await tapOn(tester, find.text('Send request'));
    await tapOn(tester, find.text('Not now'));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(booking.sent, isEmpty);
    expect(settings.consents, {'kofi'});
  });

  testWidgets('offline, it waits, then says sent', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: booking,
      settings: FakeSettingsRepository()..consents.add('ama'),
      isConnected: false,
    );
    await tapOn(tester, find.text('Send request'));
    expect(find.text('Waiting to send'), findsNWidgets(2));
    expect(find.textContaining('No internet. We will send'), findsOneWidget);
    booking.answer.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Request sent'), findsOneWidget);
    await tapOn(tester, find.text('See my visits'));
    expect(find.text('My Care'), findsWidgets);
  });

  testWidgets('a refused request never looks sent', (tester) async {
    useTallPhone(tester);
    final booking = FakeBookingRepository();
    final links = await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: booking,
      settings: FakeSettingsRepository()..consents.add('ama'),
    );
    await tapOn(tester, find.text('Send request'));
    booking.answer.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Request not sent'), findsOneWidget);
    expect(find.textContaining('NHAP-'), findsNothing);
    await tapOn(tester, find.text('Call desk'));
    expect(links, ['tel:0300000011']);
    await tapOn(tester, find.text('Book again'));
    expect(find.text('Step 1 of 3: KNUST'), findsOneWidget);
  });

  testWidgets('a request that cannot be saved says so', (tester) async {
    useTallPhone(tester);
    await _open(
      tester,
      _confirmEsi,
      auth: _patient(),
      booking: FakeBookingRepository()..isAvailable = false,
      settings: FakeSettingsRepository()..consents.add('ama'),
    );
    await tapOn(tester, find.text('Send request'));
    expect(find.textContaining('could not save your request'), findsOneWidget);
    expect(_isEnabled(tester, 'Send request'), isTrue);
  });

  testWidgets('consent and the result fit a small phone with large text', (
    tester,
  ) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    final booking = FakeBookingRepository();
    await _open(tester, _confirmEsi, auth: _patient(), booking: booking);
    await tapOn(tester, find.text('Send request'));
    await expectAccessible(tester);
    await tapOn(tester, find.text('I agree', skipOffstage: false));
    await expectAccessible(tester);
    booking.answer.complete(true);
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await tester.scrollUntilVisible(find.text('See my visits'), 100);
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('with nothing saved, the desk can still be called', (
    tester,
  ) async {
    useTallPhone(tester);
    final links = await _open(
      tester,
      _start,
      roster: FakeRosterRepository(),
      hasServices: false,
    );
    expect(
      find.text('Doctors are not saved on this phone yet'),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Call desk'));
    expect(links, ['tel:0300000011']);
  });

  testWidgets('the steps fit a small phone with large text', (tester) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    await _open(tester, _start);
    Future<void> scrollTo(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        100,
        scrollable: find
            .byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            )
            .first,
      );
      await tester.pumpAndSettle();
    }

    await expectAccessible(tester);
    await scrollTo(find.text('Dr. Esi Eshun'));
    await expectAccessible(tester);
    await tapOn(tester, find.text('Dr. Esi Eshun'));
    await expectAccessible(tester);
    await scrollTo(find.textContaining('Clinic\n'));
    await tapOn(tester, find.textContaining('Clinic\n'));
    await scrollTo(find.text('9:00 am'));
    await expectAccessible(tester);
    await tapOn(tester, find.text('9:00 am'));
    await tapOn(tester, find.text('Review booking'));
    await expectAccessible(tester);
    await scrollTo(find.text('NHIS covered'));
    await expectAccessible(tester);
    semantics.dispose();
  });
}
