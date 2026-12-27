import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/firestore_facility_repository.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';

import '../support/fakes.dart';

Map<String, dynamic> _facility(String name, {DateTime? updatedAt}) =>
    buildFacility('x', name: name, updatedAt: updatedAt).toMap();

const _schedule = {
  'departmentName': 'General outpatient',
  'serviceName': 'Consultation',
  'iconKey': 'stethoscope',
  'dayOfWeek': 1,
  'startTime': '08:00',
  'endTime': '16:00',
  'nhisCovered': true,
  'estimatedCostGhs': 50,
  'operationalStatus': 'OPEN',
  'updatedAt': '2026-12-26T12:00:00Z',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const knust = 'facilities/knust_hospital';
  final older = DateTime.utc(2020);
  final newer = DateTime.utc(2030);

  late FakeDocumentStore store;
  late FirestoreFacilityRepository repository;
  late List<Facility> bundled;

  setUp(() async {
    store = FakeDocumentStore();
    final data = BundledData();
    bundled = await data.facilities;
    repository = FirestoreFacilityRepository(store: store, bundled: data);
  });

  Future<String> knustName() async =>
      (await repository.getFacility('knust_hospital'))!.name;

  test('an empty cache falls back to the bundled facilities', () async {
    store.isOnline = false;
    final facilities = await repository.getFacilities();
    expect(facilities, hasLength(greaterThanOrEqualTo(6)));
    expect(facilities.map((f) => f.id), bundled.map((f) => f.id));
  });

  test('works when Firebase could not start', () async {
    store.isAvailable = false;
    expect(await repository.getFacilities(), bundled);
    expect(await repository.refreshFacilities(), bundled);
  });

  test('getFacilities never asks the server', () async {
    await repository.getFacilities();
    expect(store.reads, [(ReadFrom.cache, 'facilities')]);
  });

  test('a newer saved facility replaces the bundled one', () async {
    store.cache[knust] = _facility('Newer', updatedAt: newer);
    expect(await knustName(), 'Newer');
  });

  test('an older saved facility does not', () async {
    store.cache[knust] = _facility('Older', updatedAt: older);
    expect(await knustName(), 'KNUST Hospital');
  });

  test('a half-filled cache does not hide bundled facilities', () async {
    store.cache['facilities/new_clinic'] = _facility('New clinic');
    final facilities = await repository.getFacilities();
    expect(facilities, hasLength(bundled.length + 1));
  });

  test('a broken saved facility is skipped', () async {
    store.cache[knust] = {'name': 'Broken'};
    expect(await knustName(), 'KNUST Hospital');
  });

  test(
    'refreshing brings in newer facilities, and offline keeps them',
    () async {
      store.server[knust] = _facility('Newer', updatedAt: newer);
      await repository.refreshFacilities();
      store.isOnline = false;
      await repository.refreshFacilities();
      expect(await knustName(), 'Newer');
    },
  );

  test('an unknown facility is null', () async {
    expect(await repository.getFacility('nowhere'), isNull);
  });

  group('service schedules', () {
    const path = '$knust/service_schedules/opd_1';

    test('come from the server when nothing is saved', () async {
      store.server[path] = _schedule;
      expect(
        await repository.getServiceSchedules('knust_hospital'),
        hasLength(1),
      );
    });

    test('are shown from the cache, then updated once per launch', () async {
      store.cache[path] = _schedule;
      store.server[path] = {..._schedule, 'startTime': '09:00'};

      Future<String> startTime() async => (await repository.getServiceSchedules(
        'knust_hospital',
      )).single.startTime;

      expect(await startTime(), '08:00');
      await pumpEventQueue();
      expect(await startTime(), '09:00');
      await pumpEventQueue();
      expect(store.reads.where((r) => r.$1 == ReadFrom.server), hasLength(1));
    });

    test('are unavailable, not empty, when offline with none saved', () {
      store.isOnline = false;
      expect(
        repository.getServiceSchedules('knust_hospital'),
        throwsA(isA<DataUnavailableException>()),
      );
    });
  });

  group('reviews', () {
    const review = FacilityReview(
      patientUid: 'ama',
      patientName: 'Ama',
      rating: 5,
      comment: '',
    );

    test('a saved review can be read back offline', () async {
      store.isOnline = false;
      await repository.saveReview('knust_hospital', review);
      expect(store.cache.keys, ['$knust/reviews/ama']);
      final reviews = await repository.getReviews('knust_hospital');
      expect(reviews.single.patientName, 'Ama');
    });

    test('are unavailable, not empty, when offline with none saved', () {
      store.isOnline = false;
      expect(
        repository.getReviews('knust_hospital'),
        throwsA(isA<DataUnavailableException>()),
      );
    });

    test('are empty when the server says there are none', () async {
      expect(await repository.getReviews('knust_hospital'), isEmpty);
    });
  });

  test('timestamps become dates at every depth', () {
    final stamp = Timestamp.fromDate(testDate);
    final converted = datesFromTimestamps({
      'a': stamp,
      'b': {
        'c': [stamp, 1],
      },
    });
    final inner = (converted['b'] as Map)['c'] as List;
    expect((converted['a'] as DateTime).isAtSameMomentAs(testDate), isTrue);
    expect(inner.first, isA<DateTime>());
    expect(inner.last, 1);
  });
}
