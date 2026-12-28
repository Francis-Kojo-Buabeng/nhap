import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/main.dart';

import 'support/fakes.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        facilityRepositoryProvider.overrideWithValue(FakeFacilityRepository()),
        emergencyRepositoryProvider.overrideWithValue(
          FakeEmergencyRepository(),
        ),
        locationRepositoryProvider.overrideWithValue(FakeLocationRepository()),
      ],
      child: const NhapApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _title(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

void main() {
  testWidgets('opens on Home with four tabs', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Emergency help'), findsOneWidget);
    for (final label in ['Home', 'SOS', 'My Care', 'Profile']) {
      expect(_tab(label), findsOneWidget);
    }
  });

  for (final (label, title) in [
    ('My Care', 'My Care'),
    ('Profile', 'Profile'),
  ]) {
    testWidgets('the $label tab opens its screen', (tester) async {
      await _pumpApp(tester);

      await tester.tap(_tab(label));
      await tester.pumpAndSettle();

      expect(_title(title), findsOneWidget);
    });
  }

  testWidgets('the SOS tab opens its screen', (tester) async {
    await _pumpApp(tester);
    await tester.tap(_tab('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency'), findsOneWidget);
  });

  testWidgets('tabs are labelled, readable and at least 48dp', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _pumpApp(tester);

    expect(tester.takeException(), isNull);
  });
}
