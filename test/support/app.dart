import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/repositories/connection_repository.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';
import 'package:nhap/domain/repositories/settings_repository.dart';
import 'package:nhap/main.dart';

import 'fakes.dart';

/// Monday at 8:40 am, as in the designs.
final mondayMorning = DateTime.utc(2026, 12, 28, 8, 40);

final kumasi = DevicePosition(
  coordinates: const Coordinates(latitude: 6.67317, longitude: -1.56232),
  recordedAt: testDate,
);

/// Starts the real app. Returns the links it tries to open.
Future<List<String>> pumpApp(
  WidgetTester tester, {
  required FacilityRepository facilities,
  FakeRosterRepository? roster,
  FakeAuthRepository? auth,
  FakeBookingRepository? booking,
  SettingsRepository? settings,
  DevicePosition? position,
  DevicePosition? lastKnown,
  ConnectionRepository? connection,
  bool isConnected = true,
  DateTime? now,
}) async {
  final links = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null, // As in main.dart.
      overrides: [
        facilityRepositoryProvider.overrideWithValue(facilities),
        rosterRepositoryProvider.overrideWithValue(
          roster ?? FakeRosterRepository(),
        ),
        authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
        bookingRepositoryProvider.overrideWithValue(
          booking ?? FakeBookingRepository(),
        ),
        emergencyRepositoryProvider.overrideWithValue(
          FakeEmergencyRepository(guides: [buildGuide('burns')]),
        ),
        locationRepositoryProvider.overrideWithValue(
          FakeLocationRepository(
            lastKnown: lastKnown,
            current: position == null ? null : Future.value(position),
          ),
        ),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
        connectionRepositoryProvider.overrideWithValue(
          connection ?? FakeConnectionRepository(isConnected: isConnected),
        ),
        ghanaTimeProvider.overrideWithBuild((ref, _) => now ?? mondayMorning),
        linkOpenerProvider.overrideWithValue((link) async {
          links.add('$link');
          return true;
        }),
      ],
      child: const NhapApp(),
    ),
  );
  await tester.pumpAndSettle();
  return links;
}

/// Scrolls to [finder] if needed, then taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Tall enough for all of Home, so nothing waits off the screen to be built.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(411, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A small phone with text at twice the normal size.
void useSmallPhoneWithLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Nothing overflows, and buttons are big, labelled and readable.
Future<void> expectAccessible(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
