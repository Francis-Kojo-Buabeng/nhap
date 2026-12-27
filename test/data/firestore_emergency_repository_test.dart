import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/firebase/firestore_emergency_repository.dart';

import '../support/fakes.dart';

Map<String, dynamic> _numbers(String ambulance, String updatedAt) => {
  'numbers': [
    {'code': 'AMBULANCE', 'label': 'Ambulance', 'number': ambulance},
  ],
  'updatedAt': updatedAt,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'app_config/emergency_numbers';
  late FakeDocumentStore store;
  late FirestoreEmergencyRepository repository;

  setUp(() {
    store = FakeDocumentStore();
    repository = FirestoreEmergencyRepository(
      store: store,
      bundled: BundledData(),
    );
  });

  Future<String> ambulance() async => (await repository.getEmergencyNumbers())
      .numbers
      .firstWhere((n) => n.code == 'AMBULANCE')
      .number;

  test('a first launch offline has every number and guide', () async {
    store.isOnline = false;
    expect((await repository.refreshEmergencyNumbers()).numbers, hasLength(4));
    expect(await repository.refreshKnowledgePacks(), hasLength(15));
  });

  test('newer numbers from the server replace the bundled ones', () async {
    store.server[path] = _numbers('999', '2030-01-01T00:00:00Z');
    expect(await ambulance(), '193');
    await repository.refreshEmergencyNumbers();
    expect(await ambulance(), '999');
  });

  test('older, empty or broken numbers do not', () async {
    for (final saved in [
      _numbers('999', '2020-01-01T00:00:00Z'),
      {'numbers': <Object>[], 'updatedAt': '2030-01-01T00:00:00Z'},
      {'numbers': 'broken'},
    ]) {
      store.cache[path] = saved;
      expect(await ambulance(), '193');
    }
  });

  test('a newer guide replaces only its own bundled copy', () async {
    final guide = (await repository.getKnowledgePacks()).first;
    store.server['knowledge_packs/${guide.id}'] = {
      ...guide.toMap(),
      'title': 'New title',
      'updatedAt': DateTime.utc(2030),
    };
    final guides = await repository.refreshKnowledgePacks();
    expect(guides, hasLength(15));
    expect(guides.where((g) => g.title == 'New title').single.id, guide.id);
  });
}
