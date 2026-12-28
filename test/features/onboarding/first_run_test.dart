import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app.dart';
import '../../support/fakes.dart';

Future<FakeSettingsRepository> _pumpFirstRun(WidgetTester tester) async {
  final settings = FakeSettingsRepository(null, false);
  await pumpApp(
    tester,
    facilities: FakeFacilityRepository(facilities: [buildFacility('KNUST')]),
    settings: settings,
    isConnected: false,
  );
  expect(find.text('National Health Access Platform'), findsOneWidget);
  return settings;
}

Future<void> _waitForTour(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new user goes through the tour to Home, offline', (
    tester,
  ) async {
    final settings = await _pumpFirstRun(tester);
    await _waitForTour(tester);

    expect(find.text('Call for help fast'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    await tapOn(tester, find.text('Next'));
    expect(find.text('Know before you travel'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Works without data'), findsOneWidget);
    expect(find.text('3 of 3'), findsOneWidget);
    await tapOn(tester, find.text('Get started'));

    expect(settings.isWelcomeSeen, isFalse);
    await tapOn(tester, find.text('Continue as guest'));
    expect(find.text('Browsing as guest'), findsOneWidget);
    expect(find.text('KNUST'), findsOneWidget);
    expect(settings.isWelcomeSeen, isTrue);
  });

  testWidgets('a tap and Skip reach SOS quickly', (tester) async {
    final settings = await _pumpFirstRun(tester);
    await tapOn(tester, find.text('NHAP'));
    await tapOn(tester, find.text('Skip'));
    await tapOn(tester, find.text('Emergency now'));
    expect(find.text('193'), findsOneWidget);
    expect(settings.isWelcomeSeen, isTrue);
  });

  testWidgets('Back from sign in opens Home, not the welcome screen', (
    tester,
  ) async {
    await _pumpFirstRun(tester);
    await _waitForTour(tester);
    await tapOn(tester, find.text('Skip'));
    await tapOn(tester, find.text('Sign in or register'));
    expect(find.textContaining('Accounts are not ready yet'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Back'));
    expect(find.text('Browsing as guest'), findsOneWidget);
  });

  testWidgets('a returning user goes straight to Home', (tester) async {
    await pumpApp(tester, facilities: FakeFacilityRepository());
    expect(find.text('Browsing as guest'), findsOneWidget);
  });

  testWidgets('a setting that never answers does not block the app', (
    tester,
  ) async {
    await pumpApp(
      tester,
      facilities: FakeFacilityRepository(),
      settings: _StuckSettings(),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Browsing as guest'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    await _pumpFirstRun(tester);
    await expectAccessible(tester);
    await _waitForTour(tester);
    await expectAccessible(tester);
    await tapOn(tester, find.text('Skip'));
    await expectAccessible(tester);
    await tapOn(tester, find.text('Emergency now'));
    expect(find.text('193'), findsOneWidget);
    semantics.dispose();
  });
}

class _StuckSettings extends FakeSettingsRepository {
  @override
  Future<bool> hasSeenWelcome() => Completer<bool>().future;
}
