import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/theme/app_theme.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/first_aid/guide_screen.dart';
import 'package:nhap/main.dart';

import '../../support/fakes.dart';

/// The real guides, so these tests also cover the longest titles and texts.
late List<KnowledgePack> _guides;

Future<List<String>> _pump(WidgetTester tester, Widget app) async {
  final links = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      // A new key, so the second pump in a test does not keep the old state.
      key: UniqueKey(),
      overrides: [
        facilityRepositoryProvider.overrideWithValue(FakeFacilityRepository()),
        emergencyRepositoryProvider.overrideWithValue(
          FakeEmergencyRepository(guides: _guides.reversed.toList()),
        ),
        locationRepositoryProvider.overrideWithValue(FakeLocationRepository()),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        connectionRepositoryProvider.overrideWithValue(
          FakeConnectionRepository(),
        ),
        clipPlayerFactoryProvider.overrideWithValue(FakeClipPlayer.new),
        linkOpenerProvider.overrideWithValue((link) async {
          links.add('$link');
          return true;
        }),
      ],
      child: app,
    ),
  );
  await tester.pumpAndSettle();
  return links;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text, skipOffstage: false));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<List<String>> _openLibrary(WidgetTester tester) async {
  final links = await _pump(tester, const NhapApp());
  await tester.pumpAndSettle(); // The splash screen moves on to Home.
  await tester.tap(find.text('SOS'));
  await tester.pumpAndSettle();
  await _tap(tester, 'All guides');
  return links;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => _guides = await BundledData().knowledgePacks);

  testWidgets('the library lists every guide in order under two headings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openLibrary(tester);

    List<String> titles(KnowledgeKind kind) =>
        ([..._guides.where((g) => g.kind == kind)]
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
            .map((g) => g.title)
            .toList();
    final expected = [
      'Emergency steps',
      ...titles(KnowledgeKind.emergency),
      'Health information',
      ...titles(KnowledgeKind.information),
    ];
    final tops = [
      for (final text in expected) tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(expected, hasLength(17));
    // No recordings yet, so the library must not promise audio.
    expect(find.text('Saved on this phone'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a guide shows its sources, and Back returns to the library', (
    tester,
  ) async {
    final links = await _openLibrary(tester);
    await _tap(tester, 'Heavy bleeding');
    expect(find.text('Injuries'), findsOneWidget);
    final guide = _guides.firstWhere((g) => g.id == 'heavy_bleeding');
    await tester.scrollUntilVisible(find.text(guide.sources.last.name), 200);
    await tester.pumpAndSettle();
    await _tap(tester, guide.sources.first.name);
    expect(links, [guide.sources.first.url]);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Saved on this phone'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('All guides'), findsOneWidget);
  });

  testWidgets('Find the nearest hospital goes to the top of SOS', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openLibrary(tester);
    await _tap(tester, 'Asthma attack');
    await _tap(tester, 'Find the nearest hospital');
    expect(find.text('Emergency').hitTestable(), findsOneWidget);
    expect(find.text('193').hitTestable(), findsOneWidget);
  });

  testWidgets('every guide fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();

    Future<void> check() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await _openLibrary(tester);
    await check();
    for (final guide in _guides) {
      await _pump(
        tester,
        MaterialApp(
          theme: AppTheme.light,
          home: GuideScreen(guideId: guide.id),
        ),
      );
      expect(find.text(guide.title), findsOneWidget);
      await check();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -5000),
      );
      await tester.pumpAndSettle();
      await check();
    }
    semantics.dispose();
  });
}
