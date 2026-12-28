import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/firestore_roster_repository.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';

import '../support/fakes.dart';

const _rosterPath = 'clinicians/Mark/shifts/2026-12';

void main() {
  late FakeDocumentStore store;
  late FirestoreRosterRepository roster;

  Map<String, dynamic> rosterData(String code) => {
    'monthKey': '2026-12',
    'dailyCodes': {'28': code},
    'updatedAt': testDate,
  };

  int serverReads() =>
      store.reads.where((read) => read.$1 == ReadFrom.server).length;

  setUp(() {
    store = FakeDocumentStore();
    store.server.addAll({
      'clinicians/Mark': buildClinician('Mark').toMap(),
      'clinicians/Esi': buildClinician(
        'Esi',
        facilityId: 'Emena',
        departmentName: 'Child health',
      ).toMap(),
      _rosterPath: rosterData('MS'),
    });
    roster = FirestoreRosterRepository(store: store);
  });

  test('gives only the clinicians of one hospital', () async {
    final found = await roster.getClinicians('Emena');
    expect(found.map((c) => c.id), ['Esi']);
    expect(await roster.getClinicians('Himan'), isEmpty);
  });

  test('screens that ask together cause one server read', () async {
    await Future.wait([
      roster.getClinicians('KNUST'),
      roster.getClinicians('Emena'),
      roster.searchClinicians(''),
    ]);
    await roster.searchClinicians('mark');
    await pumpEventQueue();
    expect(serverReads(), 1);
  });

  test('searches name, role, specialty and department', () async {
    Future<List<String>> search(String query) async => [
      for (final c in await roster.searchClinicians(query)) c.id,
    ];
    expect(await search('mark'), ['Mark']);
    expect(await search('CHILD'), ['Esi']);
    expect(await search('medical officer'), ['Mark', 'Esi']);
    expect(await search('mark child'), isEmpty);
    expect(await roster.searchClinicians('', limit: 1), hasLength(1));
  });

  test('offline with saved clinicians, it uses them', () async {
    await roster.getClinicians('KNUST');
    store.isOnline = false;
    final later = FirestoreRosterRepository(store: store);
    expect(await later.getClinicians('KNUST'), hasLength(1));
    expect((await later.getClinician('Mark'))?.fullName, 'Dr. Mark');
    expect(await later.getClinician('Nobody'), isNull);
  });

  test('offline with nothing saved, it says it does not know', () async {
    store.isOnline = false;
    final unavailable = throwsA(isA<DataUnavailableException>());
    await expectLater(roster.getClinicians('KNUST'), unavailable);
    await expectLater(roster.searchClinicians('mark'), unavailable);
    await expectLater(roster.getRoster('Mark', '2026-12'), unavailable);

    store.isOnline = true; // A failure must not be remembered.
    expect(await roster.getClinicians('KNUST'), hasLength(1));
  });

  test('a phone that cannot read its copy never reports "none"', () async {
    await roster.getClinicians('KNUST');
    store.isAvailable = false;
    await expectLater(
      roster.searchClinicians('mark'),
      throwsA(isA<DataUnavailableException>()),
    );
  });

  test('a month with no roster is null, not an error', () async {
    expect(await roster.getRoster('Mark', '2027-01'), isNull);
    expect(await roster.getRoster('Mark', '2027-01'), isNull);
    expect(serverReads(), 1); // Asked once per launch.
  });

  test('a saved roster is shown, then updated once', () async {
    store.cache[_rosterPath] = rosterData('OF');
    final saved = await roster.getRoster('Mark', '2026-12');
    expect(saved!.dailyCodes['28'], ShiftCode.dayOff);
    await pumpEventQueue();

    final updated = await roster.getRoster('Mark', '2026-12');
    expect(updated!.dailyCodes['28'], ShiftCode.morning);
    await pumpEventQueue();
    expect(serverReads(), 1);
  });

  test('a broken roster is "we do not know", not "not published"', () async {
    store.server[_rosterPath] = {'monthKey': '2026-12'};
    await expectLater(
      roster.getRoster('Mark', '2026-12'),
      throwsA(isA<DataUnavailableException>()),
    );
  });
}
