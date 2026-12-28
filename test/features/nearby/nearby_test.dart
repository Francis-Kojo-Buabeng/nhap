import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/theme/app_theme.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/repositories/location_repository.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/nearest_facilities_view.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

import '../../support/fakes.dart';

const _kumasi = Coordinates(latitude: 6.67317, longitude: -1.56232);
const _prestea = Coordinates(latitude: 5.44, longitude: -2.14);

DevicePosition _position(Coordinates coordinates) =>
    DevicePosition(coordinates: coordinates, recordedAt: testDate);

final _facilities = [
  buildFacility(
    'Prestea',
    latitude: 5.433,
    longitude: -2.143,
    district: 'Prestea-Huni Valley',
  ),
  buildFacility('Emena', latitude: 6.6619, longitude: -1.5354),
  buildFacility('KNUST'),
];

Widget _app(FakeLocationRepository location, {List<Facility>? refreshed}) =>
    ProviderScope(
      overrides: [
        facilityRepositoryProvider.overrideWithValue(
          FakeFacilityRepository(facilities: _facilities, refreshed: refreshed),
        ),
        locationRepositoryProvider.overrideWithValue(location),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(child: NearestFacilitiesView()),
        ),
      ),
    );

void _expectInOrder(WidgetTester tester, List<String> names) {
  final tops = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
  expect(tops, [...tops]..sort());
}

/// Leaves the app and comes back, as when opening the phone settings.
void _leaveAndReturn(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  test('ranks facilities nearest first', () {
    final ranked = rankFacilities(_facilities, _kumasi);
    expect(ranked.map((r) => r.facility.id), ['KNUST', 'Emena', 'Prestea']);
    expect(ranked.first.distanceKm, closeTo(1.91, 0.02));
  });

  test('ranking works with no network, from a fake repository', () async {
    final container = ProviderContainer.test(
      overrides: [
        facilityRepositoryProvider.overrideWithValue(
          FakeFacilityRepository(facilities: _facilities),
        ),
        locationRepositoryProvider.overrideWithValue(
          FakeLocationRepository(current: Future.value(_position(_prestea))),
        ),
      ],
    );
    container.listen(nearestFacilitiesProvider, (_, _) {});
    await pumpEventQueue();
    final ranked = container.read(nearestFacilitiesProvider).value!;
    expect(ranked.first.facility.id, 'Prestea');
  });

  test('emergency units need 24-hour care and must not be closed', () {
    expect(isEmergencyUnit(buildFacility('a')), isTrue);
    expect(
      isEmergencyUnit(buildFacility('b', has24hrEmergency: false)),
      isFalse,
    );
    expect(
      isEmergencyUnit(
        buildFacility('c', operationalStatus: OperationalStatus.closed),
      ),
      isFalse,
    );
    expect(
      isEmergencyUnit(
        buildFacility('d', operationalStatus: OperationalStatus.equipmentDown),
      ),
      isTrue,
    );
  });

  test('a district centre is the average of its facilities', () {
    final centre = districtCentre(_facilities, 'Oforikrom')!;
    expect(centre.latitude, closeTo(6.67395, 1e-6));
    expect(centre.longitude, closeTo(-1.5546, 1e-6));
    expect(districtCentre(_facilities, 'Nowhere'), isNull);
  });

  test('distances are short and readable', () {
    expect(formatDistance(0), '0 m');
    expect(formatDistance(0.846), '850 m');
    expect(formatDistance(0.996), '1.0 km');
    expect(formatDistance(1.23), '1.2 km');
    expect(formatDistance(9.96), '10 km');
    expect(formatDistance(217.6), '218 km');
  });

  testWidgets('lists hospitals with distance and last updated', (tester) async {
    await tester.pumpWidget(
      _app(FakeLocationRepository(current: Future.value(_position(_kumasi)))),
    );
    await tester.pumpAndSettle();

    _expectInOrder(tester, ['KNUST', 'Emena', 'Prestea']);
    expect(find.text('1.9 km, emergency'), findsOneWidget);
    expect(find.text('Last updated Dec 26, 2026'), findsNWidgets(3));
    expect(find.text('From where you are now'), findsOneWidget);
  });

  testWidgets('shows the last known position while GPS is slow', (
    tester,
  ) async {
    final gps = Completer<DevicePosition?>();
    await tester.pumpWidget(
      _app(
        FakeLocationRepository(
          lastKnown: _position(_kumasi),
          current: gps.future,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('From your last known'), findsOneWidget);
    _expectInOrder(tester, ['KNUST', 'Prestea']);

    gps.complete(_position(_prestea));
    await tester.pumpAndSettle();
    expect(find.text('From where you are now'), findsOneWidget);
    _expectInOrder(tester, ['Prestea', 'KNUST']);
  });

  testWidgets('with location refused, a district gives the list', (
    tester,
  ) async {
    await tester.pumpWidget(_app(FakeLocationRepository()));
    await tester.pumpAndSettle();
    expect(find.text('We cannot find your location'), findsOneWidget);

    await tester.tap(find.text('Choose your district'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prestea-Huni Valley'));
    await tester.pumpAndSettle();

    expect(find.text('Around Prestea-Huni Valley'), findsOneWidget);
    _expectInOrder(tester, ['Prestea', 'KNUST']);
    // A distance from the middle of a district would mislead.
    expect(find.textContaining(' km,'), findsNothing);
  });

  testWidgets('a late GPS answer does not undo the chosen district', (
    tester,
  ) async {
    final gps = Completer<DevicePosition?>();
    await tester.pumpWidget(_app(FakeLocationRepository(current: gps.future)));
    await tester.pumpAndSettle();
    expect(find.text('Finding your location'), findsOneWidget);

    await tester.tap(find.text('Choose your district'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prestea-Huni Valley'));
    gps.complete(_position(_kumasi));
    await tester.pumpAndSettle();
    expect(find.text('Around Prestea-Huni Valley'), findsOneWidget);

    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    _expectInOrder(tester, ['KNUST', 'Prestea']);
  });

  testWidgets('Try again finds the position once it is allowed', (
    tester,
  ) async {
    final location = FakeLocationRepository();
    await tester.pumpWidget(_app(location));
    await tester.pumpAndSettle();

    location.current = Future.value(_position(_kumasi));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('From where you are now'), findsOneWidget);
  });

  for (final (problem, title, button) in [
    (LocationProblem.turnedOff, 'Location is turned off', 'Turn on location'),
    (LocationProblem.blocked, 'NHAP cannot use your location', 'Open settings'),
  ]) {
    testWidgets('$problem: opens settings, then finds the person', (
      tester,
    ) async {
      final location = FakeLocationRepository(problem: problem);
      await tester.pumpWidget(_app(location));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text('Try again'), findsNothing);

      await tester.tap(find.text(button));
      expect(location.openedSettings, [problem]);

      location.current = Future.value(_position(_kumasi));
      _leaveAndReturn(tester);
      await tester.pumpAndSettle();
      expect(find.text('From where you are now'), findsOneWidget);
    });
  }

  testWidgets('location switched on from outside the app is noticed', (
    tester,
  ) async {
    final location = FakeLocationRepository(problem: LocationProblem.turnedOff);
    await tester.pumpWidget(_app(location));
    await tester.pumpAndSettle();

    location.current = Future.value(_position(_kumasi));
    _leaveAndReturn(tester);
    await tester.pumpAndSettle();
    expect(find.text('From where you are now'), findsOneWidget);
  });

  testWidgets('after a refusal, coming back does not ask again', (
    tester,
  ) async {
    final location = FakeLocationRepository();
    await tester.pumpWidget(_app(location));
    await tester.pumpAndSettle();
    _leaveAndReturn(tester);
    await tester.pumpAndSettle();
    expect(location.attempts, 1);
  });

  testWidgets('newer data from the server replaces the list', (tester) async {
    await tester.pumpWidget(
      _app(
        FakeLocationRepository(current: Future.value(_position(_kumasi))),
        refreshed: [buildFacility('Refreshed')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Refreshed'), findsOneWidget);
    expect(find.text('KNUST'), findsNothing);
  });

  testWidgets('fits a small phone with large text, with 48dp buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      _app(FakeLocationRepository(lastKnown: _position(_kumasi))),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}
