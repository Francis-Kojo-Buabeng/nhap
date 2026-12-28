import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/firebase/firestore_facility_repository.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/repositories/connection_repository.dart';
import 'package:nhap/features/home/doctor_providers.dart';
import 'package:nhap/features/home/home_screen.dart';

import '../../support/app.dart';
import '../../support/fakes.dart';

final _always = [
  for (var day = 1; day <= 7; day++)
    OpeningHours(dayOfWeek: day, startTime: '00:00', endTime: '24:00'),
];

const _monday = [
  OpeningHours(dayOfWeek: 1, startTime: '08:00', endTime: '16:00'),
];

final _facilities = FakeFacilityRepository(
  facilities: [
    buildFacility(
      'Emena',
      latitude: 6.6619,
      longitude: -1.5354,
      nhisAccredited: false,
      openingHours: _always,
      averageRating: 4.2,
      reviewCount: 18,
    ),
    // The nearest, but with no emergency care.
    buildFacility(
      'CHPS',
      latitude: 6.6762,
      longitude: -1.5578,
      address: 'Ayeduase, Kumasi',
      has24hrEmergency: false,
      openingHours: _monday,
    ),
    buildFacility('KNUST', openingHours: _always),
  ],
);

FakeRosterRepository _roster([Map<String, ShiftCode>? codes]) =>
    FakeRosterRepository(
      clinicians: [
        buildClinician('Mark'),
        buildClinician('Esi', facilityId: 'Emena'),
      ],
      dailyCodes: codes,
    );

/// The files that ship in the app, read without the real asset bundle, which
/// does not answer inside a widget test's fake time.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

class _ChangingConnection implements ConnectionRepository {
  final changes = StreamController<bool>.broadcast();

  @override
  Stream<bool> watchIsConnected() => changes.stream;
}

class _BrokenFacilities extends FakeFacilityRepository {
  @override
  Future<List<Facility>> getBundledFacilities() =>
      Future.error(const FormatException('broken file'));
}

Finder _button(String label) => find.bySemanticsLabel(label);

void main() {
  test('greets by the time of day', () {
    expect(greeting(0), 'Good morning');
    expect(greeting(11), 'Good morning');
    expect(greeting(12), 'Good afternoon');
    expect(greeting(17), 'Good evening');
  });

  test('every shift code has plain words', () {
    for (final code in ShiftCode.values) {
      final roster = MonthShiftRoster(
        clinicianId: 'a',
        monthKey: '2026-12',
        dailyCodes: {'04': code},
        updatedAt: testDate,
      );
      final (label, _) = dutyOn(4, roster);
      expect(label, isNot(contains(code.wireValue)));
      expect(label, contains('today'));
      expect(dutyOn(5, roster).$1, 'Shift not listed today');
    }
    expect(dutyOn(4, null).$1, 'Roster not published yet');
  });

  testWidgets('shows hospitals nearest first, with hours and the nearest '
      'emergency unit', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities, position: kumasi);

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Near you'), findsOneWidget);
    // Not CHPS, which is nearer but has no emergency care.
    expect(find.text('KNUST is 1.9 km away'), findsOneWidget);
    expect(find.text('600 m, NHIS accepted'), findsOneWidget);
    expect(find.text('Closes 4:00 pm'), findsOneWidget);
    expect(find.text('Open 24 hours'), findsNWidgets(2));
    final lefts = [
      for (final name in ['CHPS', 'KNUST', 'Emena'])
        tester.getTopLeft(find.text(name)).dx,
    ];
    expect(lefts, [...lefts]..sort());
    expect(find.textContaining('No internet'), findsNothing);
  });

  testWidgets('offline, it says so and keeps the hospitals', (tester) async {
    useTallPhone(tester);
    await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      isConnected: false,
    );
    expect(
      find.text(
        'No internet. Showing information last updated Dec 26, 2026. '
        'Calls still work.',
      ),
      findsOneWidget,
    );
    expect(find.text('KNUST'), findsOneWidget);
    expect(
      find.text('Last updated Dec 26, 2026', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('first launch with no internet shows the bundled hospitals', (
    tester,
  ) async {
    useTallPhone(tester);
    final bundled = BundledData(bundle: _FileBundle());
    final hospitals = await bundled.facilities;
    await pumpApp(
      tester,
      facilities: FirestoreFacilityRepository(
        store: FakeDocumentStore()..isAvailable = false,
        bundled: bundled,
      ),
      isConnected: false,
    );
    expect(find.text(hospitals.first.name), findsOneWidget);
    await tapOn(tester, find.text(hospitals.first.name));
    await tapOn(tester, find.text('About'));
    expect(find.text(hospitals.first.aboutFullText), findsOneWidget);
  });

  testWidgets('without a position, a district puts hospitals in order', (
    tester,
  ) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities);
    expect(find.text('Hospitals'), findsNWidgets(2)); // Heading and shortcut.
    expect(find.text('Call for help or find a hospital'), findsOneWidget);
    expect(find.text('Oforikrom, NHIS accepted'), findsNWidgets(2));

    await tapOn(tester, find.text('Choose your district'));
    await tapOn(tester, find.text('Oforikrom'));
    expect(find.text('Around Oforikrom'), findsOneWidget);
    expect(find.text('KNUST is the nearest to Oforikrom'), findsOneWidget);
    expect(find.textContaining(' km'), findsNothing);
  });

  testWidgets('the doctors row is hidden when none are saved', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities, position: kumasi);
    expect(find.text('Doctors near you', skipOffstage: false), findsNothing);
  });

  testWidgets('doctors appear when the internet comes back', (tester) async {
    useTallPhone(tester);
    final connection = _ChangingConnection();
    final roster = FakeRosterRepository();
    await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      roster: roster,
      connection: connection,
    );
    connection.changes.add(false);
    await tester.pumpAndSettle();
    expect(find.text('Doctors near you'), findsNothing);

    roster.clinicians = [buildClinician('Mark')];
    connection.changes.add(true);
    await tester.pumpAndSettle();
    expect(find.text('Doctors near you'), findsOneWidget);
  });

  testWidgets('a shift that changed is noticed within a minute', (
    tester,
  ) async {
    useTallPhone(tester);
    final roster = _roster({'28': ShiftCode.morning});
    await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      roster: roster,
    );
    expect(find.text('On duty today, morning'), findsNWidgets(2));

    roster.dailyCodes = {'28': ShiftCode.leave};
    ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    ).read(ghanaTimeProvider.notifier).state = mondayMorning.add(
      const Duration(minutes: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('On leave today'), findsNWidgets(2));
  });

  testWidgets('an old position is named, and a district can replace it', (
    tester,
  ) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities, lastKnown: kumasi);
    expect(find.text('Near your last known location'), findsOneWidget);
    expect(find.text('Near you'), findsNothing);
    expect(find.text('Choose your district'), findsOneWidget);
  });

  testWidgets('a card says when equipment is down', (tester) async {
    useTallPhone(tester);
    await pumpApp(
      tester,
      facilities: FakeFacilityRepository(
        facilities: [
          buildFacility(
            'Prestea',
            openingHours: _always,
            operationalStatus: OperationalStatus.equipmentDown,
          ),
        ],
      ),
    );
    expect(find.text('Equipment down'), findsOneWidget);
    expect(find.text('Open 24 hours'), findsOneWidget);
  });

  testWidgets('a hospital page that cannot load offers Try again', (
    tester,
  ) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _BrokenFacilities(), roster: _roster());
    await tapOn(tester, find.text('Search hospitals and doctors'));
    await tapOn(tester, find.text('Dr. Mark'));
    expect(find.textContaining('We could not load the hospital.'), findsOne);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('doctors near you show today\'s shift', (tester) async {
    useTallPhone(tester);
    await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      roster: _roster({'28': ShiftCode.morning}),
    );
    await tester.ensureVisible(
      find.text('Doctors near you', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dr. Mark'), findsOneWidget);
    expect(find.text('Medical officer, Eye care'), findsNWidgets(2));
    expect(find.text('On duty today, morning'), findsNWidgets(2));
  });

  testWidgets('every button leads somewhere, and Back returns to Home', (
    tester,
  ) async {
    useTallPhone(tester);
    final links = await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      roster: _roster(),
    );
    for (final (button, screen) in [
      (find.byTooltip('Sign in'), 'Accounts are not ready yet'),
      (find.text('Search hospitals and doctors'), 'Search'),
      (find.text('Hospitals'), 'Find a hospital'),
      (find.text('Book').first, 'You cannot book in the app yet'),
      (find.text('Doctor chat'), 'You cannot chat with a doctor'),
      (find.text('First aid'), 'First-aid guides'),
      (find.text('See all'), 'Find a hospital'),
      (find.text('KNUST').first, 'Directions'),
      (_button('Book at CHPS'), 'Call CHPS'),
      (find.text('Dr. Mark', skipOffstage: false), 'Directions'),
      (
        find.text('Community forum', skipOffstage: false),
        'The forum is not open yet',
      ),
    ]) {
      await tapOn(tester, button);
      expect(find.textContaining(screen), findsWidgets, reason: screen);
      await tapOn(tester, find.byTooltip('Back'));
      expect(find.byType(HomeScreen), findsOneWidget, reason: screen);
    }
    await tapOn(tester, _button('Call CHPS'));
    expect(links, ['tel:0300000011']);
    await tapOn(tester, find.text('Emergency help'));
    expect(find.text('193'), findsOneWidget);
  });

  testWidgets('a guide opened from Home goes back to the library', (
    tester,
  ) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities);
    await tapOn(tester, find.text('First aid'));
    await tapOn(tester, find.text('Title of burns'));
    expect(find.text('Press hard.'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('First-aid guides'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('Browsing as guest'), findsOneWidget);
  });

  testWidgets('the list filters by NHIS and by town', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities, position: kumasi);
    await tapOn(tester, find.text('See all'));
    expect(find.text('4.2 (18 reviews)'), findsOneWidget);
    expect(find.text('No reviews yet'), findsNWidgets(2));

    await tapOn(tester, find.text('Accepts NHIS only'));
    expect(find.text('Emena'), findsNothing);
    expect(find.text('KNUST'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ayeduase');
    await tester.pumpAndSettle();
    expect(find.text('CHPS'), findsOneWidget);
    expect(find.text('KNUST'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nowhere');
    await tester.pumpAndSettle();
    expect(find.textContaining('No hospital matches'), findsOneWidget);
  });

  testWidgets('search shows hospitals and doctors under their headings', (
    tester,
  ) async {
    useTallPhone(tester);
    final roster = _roster();
    await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
      roster: roster,
    );
    await tapOn(tester, find.text('Search hospitals and doctors'));

    // Three quick letters cause one doctor search.
    for (final text in ['e', 'es', 'esi']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(roster.searches, ['', 'esi']);
    expect(find.text('Hospitals'), findsNothing);
    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Dr. Esi'), findsOneWidget);
    expect(find.text('Roster not published yet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'emena');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Hospitals'), findsOneWidget);
    expect(find.text('Doctors'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.textContaining('No hospital or doctor'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('No hospital or doctor'), findsOneWidget);
  });

  testWidgets('search says when doctors are not saved', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester, facilities: _facilities);
    await tapOn(tester, find.text('Search hospitals and doctors'));
    await tester.enterText(find.byType(TextField), 'mark');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Doctors are not saved'), findsOneWidget);
    expect(find.textContaining('No hospital or doctor'), findsNothing);
  });

  testWidgets('an unknown hospital does not break the page', (tester) async {
    useTallPhone(tester);
    await pumpApp(
      tester,
      facilities: FakeFacilityRepository(facilities: [buildFacility('KNUST')]),
      position: kumasi,
      roster: FakeRosterRepository(
        clinicians: [buildClinician('Ama', facilityId: 'Unknown')],
      ),
    );
    await tapOn(tester, find.text('Search hospitals and doctors'));
    await tapOn(tester, find.text('Dr. Ama'));
    expect(
      find.text('This hospital is not saved on this phone.'),
      findsOneWidget,
    );
  });

  testWidgets('fits a small phone with large text', (tester) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      facilities: _facilities,
      roster: _roster({'28': ShiftCode.wholeDay}),
      position: kumasi,
      isConnected: false,
    );
    await expectAccessible(tester);
    for (final target in ['First aid', 'KNUST', 'Community forum']) {
      await tester.scrollUntilVisible(
        find.text(target),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await expectAccessible(tester);
    }
    for (final (open, last) in [
      ('Search hospitals and doctors', 'Dr. Mark'),
      ('Hospitals', 'Emena'),
      ('Book', 'Find a hospital'),
    ]) {
      await tester.drag(find.byType(ListView).first, const Offset(0, 5000));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(open),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tapOn(tester, find.text(open).first);
      await expectAccessible(tester);
      await tester.scrollUntilVisible(
        find.text(last),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await expectAccessible(tester);
      await tapOn(tester, find.byTooltip('Back'));
    }
    semantics.dispose();
  });

  testWidgets('the hospital page fits, calls and navigates', (tester) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    final links = await pumpApp(
      tester,
      facilities: _facilities,
      position: kumasi,
    );
    await tester.scrollUntilVisible(
      find.text('CHPS'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapOn(tester, find.text('CHPS'));
    await expectAccessible(tester);
    for (final label in ['Call desk', 'Directions']) {
      await tester.scrollUntilVisible(
        find.text(label),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tapOn(tester, find.text(label));
      await expectAccessible(tester);
    }
    expect(links.first, 'tel:0300000011');
    expect(links.last, contains('google.com/maps/dir'));
    semantics.dispose();
  });
}
