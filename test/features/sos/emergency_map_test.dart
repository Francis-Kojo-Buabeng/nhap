import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/number_badge.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';
import 'package:nhap/features/sos/emergency_map.dart';
import 'package:nhap/features/sos/emergency_map_data.dart';
import 'package:nhap/main.dart';

import '../../support/fakes.dart';

const _kumasi = Coordinates(latitude: 6.67317, longitude: -1.56232);
const _london = Coordinates(latitude: 51.5, longitude: -0.12);

final _facilities = [
  buildFacility(
    'effia',
    name: 'Effia Nkwanta Regional Hospital',
    latitude: 4.9244,
    longitude: -1.7429,
    district: 'Sekondi',
  ),
  buildFacility(
    'emena',
    name: 'Emena Community Hospital',
    latitude: 6.6619,
    longitude: -1.5354,
  ),
  buildFacility('knust', name: 'KNUST Hospital'),
  buildFacility('chps', name: 'Ayeduase CHPS', has24hrEmergency: false),
  buildFacility(
    'closed',
    name: 'Closed Hospital',
    operationalStatus: OperationalStatus.closed,
  ),
];

List<Override> _overrides(Coordinates? position, {List<String>? links}) => [
  facilityRepositoryProvider.overrideWithValue(
    FakeFacilityRepository(facilities: _facilities),
  ),
  emergencyRepositoryProvider.overrideWithValue(FakeEmergencyRepository()),
  locationRepositoryProvider.overrideWithValue(
    FakeLocationRepository(
      current: position == null
          ? null
          : Future.value(
              DevicePosition(coordinates: position, recordedAt: testDate),
            ),
    ),
  ),
  linkOpenerProvider.overrideWithValue((link) async {
    links?.add('$link');
    return true;
  }),
];

/// Test text is much wider than ours, so positions need the real fonts.
Future<void> _loadAppFonts() async {
  for (final (family, file) in [
    ('Archivo', 'Archivo[wdth,wght].ttf'),
    ('SourceSans3', 'SourceSans3[wght].ttf'),
  ]) {
    await (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file'))).load();
  }
}

Future<ProviderContainer> _container(Coordinates? position) async {
  final container = ProviderContainer.test(overrides: _overrides(position));
  container.listen(emergencyMapProvider, (_, _) {});
  await pumpEventQueue();
  return container;
}

/// Opens the real app on SOS. Returns the links it tries to open.
Future<List<String>> _openSos(
  WidgetTester tester, {
  Coordinates? position = _kumasi,
}) async {
  final links = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(position, links: links),
      child: const NhapApp(),
    ),
  );
  await tester.pumpAndSettle(); // The splash screen moves on to Home.
  await tester.tap(find.text('SOS'));
  await tester.pumpAndSettle();
  return links;
}

Future<void> _openMap(WidgetTester tester) async {
  await tester.tap(find.text('Open map'));
  await tester.pumpAndSettle();
}

MapCamera _camera(WidgetTester tester) =>
    MapCamera.of(tester.element(find.byType(MarkerLayer).last));

void main() {
  RankedFacility at(double km) =>
      (facility: buildFacility('$km'), distanceKm: km);

  test('the map opens on the nearest unit and others only if close', () {
    List<double> shown(List<double> distances) => [
      for (final unit in unitsInView([for (final km in distances) at(km)]))
        unit.distanceKm,
    ];
    expect(shown([]), isEmpty);
    expect(shown([1.9, 3.2, 152, 195]), [1.9, 3.2]);
    expect(shown([1, 2, 3, 4]), [1, 2, 3]);
    expect(shown([100, 150, 250]), [100, 150]);
  });

  test('pin names drop common words but are never empty', () {
    expect(pinName('KNUST Hospital'), 'KNUST');
    expect(pinName('Emena Community Hospital'), 'Emena');
    expect(pinName('Effia Nkwanta Regional Hospital'), 'Effia Nkwanta');
    expect(pinName('Hospital'), 'Hospital');
  });

  test('pins are emergency units, numbered like the list', () async {
    final data = (await _container(_kumasi)).read(emergencyMapProvider);
    expect(
      [for (final u in data.units) (u.number, u.facility.id)],
      [(1, 'knust'), (2, 'emena'), (3, 'effia')],
    );
    expect(data.nearest?.facility.id, 'knust');
    expect(data.frame, hasLength(3)); // You, KNUST and Emena.
  });

  test('without a position, all units show on the whole country', () async {
    final data = (await _container(null)).read(emergencyMapProvider);
    expect(data.units, hasLength(3));
    expect(data.units.every((u) => u.number == null), isTrue);
    expect(data.you, isNull);
    expect(data.nearest, isNull);
    expect(data.frame.first.latitude, 4.7);
  });

  test('a district gives order, but no "You", line or distance', () async {
    final container = await _container(_kumasi);
    container.read(nearbyOriginProvider.notifier).chooseDistrict('Sekondi');
    await pumpEventQueue();
    final data = container.read(emergencyMapProvider);
    expect(data.units.first.facility.id, 'effia');
    expect(data.units.first.distanceKm, isNull);
    expect(data.you, isNull);
    expect(data.nearest, isNull);
    expect(data.frame, hasLength(1));
  });

  test('outside Ghana, the map shows the country without "You"', () async {
    final data = (await _container(_london)).read(emergencyMapProvider);
    expect(data.you, isNull);
    expect(data.frame.first.latitude, 4.7);
  });

  testWidgets('SOS shows You, distances and an honest line', (tester) async {
    await _openSos(tester);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('KNUST 1.9 km'), findsOneWidget);
    expect(find.text(straightLineNote), findsOneWidget);
    expect(find.text(mapCredit), findsOneWidget);
    expect(find.byType(PolylineLayer<Object>), findsOneWidget);
  });

  testWidgets('dragging the small map scrolls the page', (tester) async {
    await _openSos(tester);
    final before = tester.getTopLeft(find.text('193')).dy;
    await tester.drag(find.byType(EmergencyMap), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(find.text('Map'), findsNothing);
    expect(tester.getTopLeft(find.text('193')).dy, lessThan(before));
  });

  testWidgets('without a position, the map has no You and no line', (
    tester,
  ) async {
    await _openSos(tester, position: null);
    expect(find.byType(EmergencyMap), findsOneWidget);
    expect(find.text('You'), findsNothing);
    expect(find.text(straightLineNote), findsNothing);

    await _openMap(tester);
    final hint = find.text('Tap a hospital to call or navigate.');
    final panel = find.ancestor(
      of: hint,
      matching: find.byType(SingleChildScrollView),
    );
    expect(tester.getSize(panel).width, 800); // The full screen width.
    expect(find.byTooltip('Back to me'), findsNothing);
  });

  testWidgets('tapping a pin shows that hospital, with Navigate and Call', (
    tester,
  ) async {
    final links = await _openSos(tester);
    await _openMap(tester);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('KNUST Hospital'), findsOneWidget); // Nearest at first.

    final pins = find.descendant(
      of: find.byType(MarkerLayer),
      matching: find.text('2'),
    );
    await tester.tap(pins.last);
    await tester.pumpAndSettle();
    expect(find.text('Emena Community Hospital'), findsOneWidget);
    expect(find.text('KNUST Hospital'), findsNothing);

    await tester.tap(find.byTooltip('Navigate to Emena Community Hospital'));
    await tester.tap(find.byTooltip('Call Emena Community Hospital'));
    await tester.pumpAndSettle();
    expect(links.first, contains('6.6619'));
    expect(links.last, 'tel:0300000013');
  });

  testWidgets('Back to me returns after dragging the full map', (tester) async {
    await _openSos(tester);
    await _openMap(tester);
    final start = _camera(tester).center;
    await tester.dragFrom(const Offset(400, 200), const Offset(150, 60));
    await tester.pumpAndSettle();
    expect(_camera(tester).center, isNot(start));

    await tester.tap(find.byTooltip('Back to me'));
    await tester.pumpAndSettle();
    expect(_camera(tester).center.latitude, closeTo(start.latitude, 1e-6));
    expect(_camera(tester).center.longitude, closeTo(start.longitude, 1e-6));
  });

  testWidgets('the map only asks for tiles that are in the app', (
    tester,
  ) async {
    final asked = <String>{};
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (message) async {
        final key = Uri.decodeFull(
          utf8.decode(
            message!.buffer.asUint8List(
              message.offsetInBytes,
              message.lengthInBytes,
            ),
          ),
        );
        if (key.startsWith('assets/tiles/')) {
          asked.add(key);
          return null;
        }
        final file = File('build/unit_test_assets/$key');
        return file.existsSync()
            ? ByteData.sublistView(file.readAsBytesSync())
            : null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    await _openSos(tester);
    await _openMap(tester);
    final map = tester
        .widgetList<FlutterMap>(find.byType(FlutterMap))
        .last
        .mapController!;
    for (final place in const [
      LatLng(6.68, -1.57), // Kumasi
      LatLng(6.58, -1.45), // A corner of the Kumasi streets
      LatLng(5.44, -2.14), // Prestea
      LatLng(4.92, -1.75), // Takoradi
      LatLng(9.4, -0.85), // Tamale, with no streets
      LatLng(4.7, -3.3), // The corners of the map
      LatLng(11.2, 1.25),
    ]) {
      for (var zoom = 5.0; zoom <= 16; zoom += 0.5) {
        map.move(place, zoom);
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    // A missing file reports an error per tile. Only the list matters here.
    while (tester.takeException() != null) {}

    expect(asked.length, greaterThan(150));
    expect([
      for (final key in asked)
        if (!File(key).existsSync()) key,
    ], isEmpty);
  });

  testWidgets('no part of the map stays empty when it is drawn again', (
    tester,
  ) async {
    Future<void> show(List<LatLng> frame) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 411,
              height: 260,
              child: EmergencyMap(
                key: ValueKey(frame.join()),
                data: EmergencyMapData(units: const [], frame: frame),
                padding: const EdgeInsets.all(60),
              ),
            ),
          ),
        ),
      );
      // Real time, because pictures are not decoded in test time.
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    // The whole country first, as before the person is found. This leaves
    // tiles in memory, which load at once the second time.
    await show([const LatLng(4.7, -3.3), const LatLng(11.2, 1.25)]);
    await show([const LatLng(9.4, -0.85), const LatLng(6.686, -1.5738)]);
    final tiles = tester.widgetList<RawImage>(find.byType(RawImage));
    expect(tiles, isNotEmpty);
    expect(tiles.where((tile) => tile.image == null), isEmpty);
  });

  testWidgets('the full map fits a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();
    await _openSos(tester);
    await tester.scrollUntilVisible(
      find.text('Open map'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await _openMap(tester);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  // Keep these last: loaded fonts stay for the tests after them, and the
  // contrast check above cannot read thin letters.
  for (final (width, textScale) in [
    (320.0, 1.0),
    (320.0, 2.0),
    (411.0, 1.0),
    (411.0, 2.0),
  ]) {
    testWidgets('nothing covers You or the nearest pin at $width wide and text '
        'size $textScale', (tester) async {
      await tester.runAsync(_loadAppFonts);
      tester.view.physicalSize = Size(width, 890);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      void check(String where, Coordinates you, List<Finder> covers) {
        final shown = [
          find.descendant(
            of: find.byType(MarkerLayer),
            matching: find.widgetWithText(NumberBadge, '1'),
          ),
          find.widgetWithText(MapLabel, 'You'),
          find.descendant(
            of: find.byType(MarkerLayer),
            matching: find.textContaining('KNUST'),
          ),
        ];
        for (final cover in covers) {
          for (final item in shown) {
            final (top, below) = (tester.getRect(cover), tester.getRect(item));
            expect(
              top.overlaps(below),
              isFalse,
              reason: '$where: $cover $top covers $item $below',
            );
          }
        }
        final dot = tester.getRect(
          find.descendant(
            of: find.byType(MarkerLayer),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.constraints?.maxWidth == 24,
            ),
          ),
        );
        expect(
          tester.getRect(shown.last).overlaps(dot),
          isFalse,
          reason: '$where: the label of the nearest pin covers the dot',
        );
        final markers = tester
            .widget<MarkerLayer>(find.byType(MarkerLayer))
            .markers;
        expect(
          markers.last.point.latitude,
          you.latitude,
          reason: '$where: "You" is drawn last, so no pin covers it',
        );
      }

      // Between KNUST and Emena, then all around KNUST Hospital, about 1 km away.
      for (final (north, east) in [
        (-1.4, 1.3),
        (1, 0),
        (1, 1),
        (0, 1),
        (-1, 1),
        (-1, 0),
        (-1, -1),
        (0, -1),
        (1, -1),
      ]) {
        await tester.pumpWidget(const SizedBox()); // Starts the app again.
        final you = Coordinates(
          latitude: 6.686 + north * 0.009,
          longitude: -1.5738 + east * 0.009,
        );
        await _openSos(tester, position: you);
        final notes = [
          find.widgetWithText(MapLabel, straightLineNote),
          find.byType(MapCredit),
        ];
        final openMap = find.widgetWithText(FilledButton, 'Open map');
        check('SOS, person at $north, $east', you, [openMap, ...notes]);
        await tester.ensureVisible(openMap);
        await tester.pumpAndSettle();
        await tester.tap(openMap);
        await tester.pumpAndSettle();
        check('Full map, person at $north, $east', you, [
          find.byIcon(Icons.my_location),
          ...notes,
        ]);
      }
    });
  }
}
