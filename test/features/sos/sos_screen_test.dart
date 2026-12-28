import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/main.dart';

import '../../support/fakes.dart';

final _guides = [
  buildGuide('heavy_bleeding', keywords: ['bleed']),
  buildGuide('sprains', kind: KnowledgeKind.information, keywords: ['sprain']),
];

/// Opens the real app on the SOS tab. Returns the links it tries to open.
Future<List<String>> _openSos(
  WidgetTester tester, {
  FakeEmergencyRepository? emergency,
  bool canOpenLinks = true,
  bool hasPosition = true,
}) async {
  final links = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        facilityRepositoryProvider.overrideWithValue(
          FakeFacilityRepository(
            facilities: [
              buildFacility('KNUST'),
              buildFacility('CHPS', has24hrEmergency: false),
            ],
          ),
        ),
        emergencyRepositoryProvider.overrideWithValue(
          emergency ?? FakeEmergencyRepository(guides: _guides),
        ),
        locationRepositoryProvider.overrideWithValue(
          FakeLocationRepository(
            current: hasPosition
                ? Future.value(
                    DevicePosition(
                      coordinates: const Coordinates(
                        latitude: 6.67317,
                        longitude: -1.56232,
                      ),
                      recordedAt: testDate,
                    ),
                  )
                : null,
          ),
        ),
        linkOpenerProvider.overrideWithValue((link) async {
          links.add('$link');
          return canOpenLinks;
        }),
      ],
      child: const NhapApp(),
    ),
  );
  await tester.pumpAndSettle(); // The splash screen moves on to Home.
  await tester.tap(find.text('SOS'));
  await tester.pumpAndSettle();
  return links;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every emergency line opens the dialler', (tester) async {
    final links = await _openSos(tester);
    for (final number in ['193', '112', '191', '192']) {
      await _tap(tester, find.text(number));
    }
    expect(links, ['tel:193', 'tel:112', 'tel:191', 'tel:192']);
  });

  testWidgets('bundled numbers show while the cache is slow, then newer ones', (
    tester,
  ) async {
    final saved = Completer<EmergencyNumberList>();
    final emergency = FakeEmergencyRepository(saved: saved.future);
    await _openSos(tester, emergency: emergency);
    expect(find.text('193'), findsOneWidget);

    saved.complete(buildNumbers(ambulance: '999'));
    await tester.pumpAndSettle();
    expect(find.text('999'), findsOneWidget);
    expect(find.text('193'), findsNothing);
    expect(emergency.numberRefreshes, 1);
  });

  testWidgets('with no phone app, the number is shown', (tester) async {
    await _openSos(tester, canOpenLinks: false);
    await _tap(tester, find.text('193'));
    expect(
      find.text('We could not open the phone app. Call 193.'),
      findsOneWidget,
    );
  });

  testWidgets('lists emergency units only, with Navigate and Call', (
    tester,
  ) async {
    final links = await _openSos(tester);
    expect(find.text('CHPS'), findsNothing);
    expect(find.textContaining('6.67317, -1.56232.'), findsOneWidget);
    await _tap(tester, find.byTooltip('Navigate to KNUST'));
    await _tap(tester, find.byTooltip('Call KNUST'));
    expect(links.first, contains('google.com/maps/dir'));
    expect(links.last, 'tel:0300000013');
  });

  testWidgets('without a position, calling and guides still work', (
    tester,
  ) async {
    await _openSos(tester, hasPosition: false);
    expect(find.text('We cannot find your location'), findsOneWidget);
    expect(find.text('193'), findsOneWidget);
    expect(find.text('Bleeding', skipOffstage: false), findsOneWidget);
  });

  testWidgets('describing the emergency suggests a guide', (tester) async {
    await _openSos(tester);
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'lost my keys');
    await tester.pumpAndSettle();
    expect(
      find.text('No matching guide. Call 193 if it is serious.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'he is bleeding');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Open guide: Title of heavy_bleeding'));
    expect(find.text('Press hard.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  for (final words in ['bleeding', 'sprained']) {
    testWidgets('"$words": Call 193 is above the steps and dials', (
      tester,
    ) async {
      final links = await _openSos(tester);
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), words);
      await tester.pumpAndSettle();
      await _tap(tester, find.textContaining('Open guide:'));

      final warning = tester.getTopLeft(find.text('Call 193')).dy;
      final step = tester.getTopLeft(find.text('Press hard.')).dy;
      expect(warning, lessThan(step));
      await _tap(tester, find.text('Call 193'));
      expect(links, ['tel:193']);
    });
  }

  testWidgets('fits a small phone with large text, with 48dp buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();
    await _openSos(tester);

    Future<void> check() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await check();
    await tester.ensureVisible(find.byType(TextField, skipOffstage: false));
    await tester.pumpAndSettle();
    await check();
    await _tap(tester, find.text('Bleeding'));
    await check();
    semantics.dispose();
  });
}
