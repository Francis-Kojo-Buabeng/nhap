import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/parse_documents.dart';
import 'package:nhap/data/newest_copy.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/domain/repositories/emergency_repository.dart';

class FirestoreEmergencyRepository implements EmergencyRepository {
  const FirestoreEmergencyRepository({
    required this._store,
    required this._bundled,
  });

  final DocumentStore _store;
  final BundledData _bundled;

  static const _numbersPath = 'app_config/emergency_numbers';
  static const _maxGuides = 100;

  @override
  Future<EmergencyNumberList> getBundledEmergencyNumbers() =>
      _bundled.emergencyNumbers;

  @override
  Future<EmergencyNumberList> getEmergencyNumbers() async {
    final bundled = await _bundled.emergencyNumbers;
    try {
      final data = await _store.get(_numbersPath, from: ReadFrom.cache);
      if (data == null) return bundled;
      final saved = EmergencyNumberList.fromMap(data);
      // An empty list would leave SOS with nothing to call.
      if (saved.numbers.isEmpty) return bundled;
      return saved.updatedAt.isBefore(bundled.updatedAt) ? bundled : saved;
    } on DataUnavailableException {
      return bundled;
    } on FormatException {
      return bundled;
    }
  }

  @override
  Future<EmergencyNumberList> refreshEmergencyNumbers() async {
    try {
      await _store.get(_numbersPath, from: ReadFrom.server);
    } on DataUnavailableException {
      // Offline or over the quota: the local copy is still good.
    }
    return getEmergencyNumbers();
  }

  @override
  Future<List<KnowledgePack>> getBundledKnowledgePacks() =>
      _bundled.knowledgePacks;

  @override
  Future<List<KnowledgePack>> getKnowledgePacks() async {
    final bundled = await _bundled.knowledgePacks;
    try {
      return mergeNewest(
        bundled: bundled,
        saved: parseDocuments(
          await _store.list(
            'knowledge_packs',
            from: ReadFrom.cache,
            limit: _maxGuides,
          ),
          (document) => KnowledgePack.fromMap(document.data, id: document.id),
        ),
        idOf: (guide) => guide.id,
        updatedAtOf: (guide) => guide.updatedAt,
      );
    } on DataUnavailableException {
      return bundled;
    }
  }

  @override
  Future<List<KnowledgePack>> refreshKnowledgePacks() async {
    try {
      await _store.list(
        'knowledge_packs',
        from: ReadFrom.server,
        limit: _maxGuides,
      );
    } on DataUnavailableException {
      // Offline or over the quota: the local copy is still good.
    }
    return getKnowledgePacks();
  }
}
