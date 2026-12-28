import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';

/// Loads through [rootBundle], so a file missing from `pubspec.yaml` also fails.
Future<Map<String, dynamic>> _load(String name) async =>
    jsonDecode(await rootBundle.loadString('assets/data/$name.json'))
        as Map<String, dynamic>;

List<Map<String, dynamic>> _items(Map<String, dynamic> file, String key) =>
    (file[key] as List).cast<Map<String, dynamic>>();

final _time = RegExp(r'^(([01]\d|2[0-3]):[0-5]\d|24:00)$');

void _expectUnique(Iterable<Object> values) =>
    expect(values.toSet(), hasLength(values.length));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<FacilityDepartment> departments;
  late List<Facility> facilities;
  late List<KnowledgePack> guides;
  late EmergencyNumberList numbers;

  setUpAll(() async {
    departments = _items(
      await _load('departments'),
      'departments',
    ).map(FacilityDepartment.fromMap).toList();
    facilities = [
      for (final map in _items(await _load('facilities'), 'facilities'))
        Facility.fromMap(map, id: map['id'] as String),
    ];
    guides = [
      for (final map in _items(
        await _load('knowledge_packs'),
        'knowledgePacks',
      ))
        KnowledgePack.fromMap(map, id: map['id'] as String),
    ];
    numbers = EmergencyNumberList.fromMap(await _load('emergency_numbers'));
  });

  test('departments have unique codes and names', () {
    _expectUnique(departments.map((d) => d.code));
    _expectUnique(departments.map((d) => d.label));
  });

  test('there are at least 6 facilities, all different', () {
    expect(facilities.length, greaterThanOrEqualTo(6));
    _expectUnique(facilities.map((f) => f.id));
    _expectUnique(facilities.map((f) => f.name));
    _expectUnique(facilities.map((f) => f.photoUrl));
  });

  test('every facility photo is bundled, is a real JPG and is small', () async {
    for (final facility in facilities) {
      final photo = await rootBundle.load(facility.photoUrl);
      // Every JPG file starts with these two bytes. A renamed PNG does not.
      expect(photo.getUint16(0), 0xFFD8, reason: facility.photoUrl);
      expect(photo.lengthInBytes, lessThan(300 * 1024));
    }
  });

  test('every facility department comes from the shared list', () {
    final shared = {for (final d in departments) d.code: d.toMap()};
    for (final facility in facilities) {
      expect(facility.departments, isNotEmpty, reason: facility.id);
      _expectUnique(facility.departments.map((d) => d.code));
      for (final department in facility.departments) {
        expect(
          department.toMap(),
          shared[department.code],
          reason: '${facility.id}: ${department.code}',
        );
      }
    }
  });

  test('every facility has a known level and a place in Ghana', () {
    for (final facility in facilities) {
      // An unknown level is read as OTHER, which would hide a typing mistake.
      expect(facility.level, isNot(FacilityLevel.other), reason: facility.id);
      expect(facility.latitude, inInclusiveRange(4.5, 11.5));
      expect(facility.longitude, inInclusiveRange(-3.5, 1.5));
    }
  });

  test('phone numbers can be dialled, and WhatsApp ones are international', () {
    for (final facility in facilities) {
      expect(facility.deskPhone, matches(RegExp(r'^0\d{9}$')));
      expect(facility.emergencyPhone, matches(RegExp(r'^0\d{9}$')));
      expect(facility.whatsappPhone, matches(RegExp(r'^233\d{9}$')));
    }
  });

  test('opening hours are valid, and all day matches 24-hour emergency', () {
    for (final facility in facilities) {
      _expectUnique(facility.openingHours.map((h) => h.dayOfWeek));
      for (final hours in facility.openingHours) {
        expect(hours.dayOfWeek, inInclusiveRange(1, 7));
        expect(hours.startTime, matches(_time));
        expect(hours.endTime, matches(_time));
        expect(hours.startTime.compareTo(hours.endTime), isNegative);
      }
      final alwaysOpen =
          facility.openingHours.length == 7 &&
          facility.openingHours.every(
            (h) => h.startTime == '00:00' && h.endTime == '24:00',
          );
      expect(alwaysOpen, facility.has24hrEmergency, reason: facility.id);
    }
  });

  test('guides are complete and in a clear order', () {
    expect(guides, isNotEmpty);
    _expectUnique(guides.map((g) => g.id));
    _expectUnique(guides.map((g) => (g.kind, g.sortOrder)));
    for (final guide in guides) {
      expect(guide.steps, isNotEmpty, reason: guide.id);
      expect(guide.keywords, isNotEmpty, reason: guide.id);
      for (final keyword in guide.keywords) {
        expect(keyword, keyword.toLowerCase());
      }
      for (final text in [
        guide.title,
        guide.summary,
        guide.warningText,
        for (final step in guide.steps) ...[step.title, step.text],
      ]) {
        expect(text.trim(), isNotEmpty, reason: guide.id);
      }
    }
  });

  test('every guide names at least one web source', () {
    for (final guide in guides) {
      expect(guide.sources, isNotEmpty, reason: guide.id);
      for (final source in guide.sources) {
        expect(source.name.trim(), isNotEmpty, reason: guide.id);
        expect(source.url, startsWith('https://'), reason: guide.id);
      }
    }
  });

  test('guide order has no gaps, so no topic is missing', () {
    List<int> order(KnowledgeKind kind) => [
      for (final guide in guides)
        if (guide.kind == kind) guide.sortOrder,
    ]..sort();
    expect(order(KnowledgeKind.emergency), [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(order(KnowledgeKind.information), [1, 2, 3, 4, 5, 6, 7]);
  });

  test('guides list only audio files that exist, in English or Twi', () {
    for (final guide in guides) {
      for (final MapEntry(:key, :value) in guide.audioAssets.entries) {
        expect(key, isIn(['en', 'tw']), reason: guide.id);
        expect(File(value).existsSync(), isTrue, reason: value);
        // Flutter bundles a folder only when pubspec.yaml names it.
        expect(
          File('pubspec.yaml').readAsStringSync(),
          contains('- assets/audio/'),
        );
      }
      if (guide.audioAssets.isNotEmpty) {
        expect(guide.audioAssets, contains('en'), reason: guide.id);
      }
    }
  });

  test('the four emergency lines are present', () {
    expect(numbers.numbers.map((n) => n.number).toSet(), {
      '112',
      '191',
      '192',
      '193',
    });
    _expectUnique(numbers.numbers.map((n) => n.code));
  });

  test('no text breaks the wording rules or is a placeholder', () {
    final banned = RegExp(
      r'\b(demo|sample|simulated|co-?pay(ment)?)\b'
      r'|to be added|step title|draft text|lorem',
      caseSensitive: false,
    );
    for (final file in Directory('assets/data').listSync().whereType<File>()) {
      expect(
        banned.allMatches(file.readAsStringSync()).map((m) => m[0]),
        isEmpty,
        reason: file.path,
      );
    }
  });
}
