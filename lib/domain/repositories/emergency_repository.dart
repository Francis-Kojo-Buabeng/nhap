import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';

/// Emergency numbers and first-aid guides.
///
/// The `get` methods never wait for sign-in or the network, and they always
/// have a bundled copy to return, but reading the saved copy can take a few
/// seconds. The `getBundled` methods answer at once. The `refresh` methods ask the server, then
/// return the best copy. They do not throw when offline or over the quota.
///
/// For the nearest hospital, use `FacilityRepository.getFacilities`.
abstract interface class EmergencyRepository {
  Future<EmergencyNumberList> getBundledEmergencyNumbers();

  Future<EmergencyNumberList> getEmergencyNumbers();

  Future<EmergencyNumberList> refreshEmergencyNumbers();

  Future<List<KnowledgePack>> getBundledKnowledgePacks();

  Future<List<KnowledgePack>> getKnowledgePacks();

  Future<List<KnowledgePack>> refreshKnowledgePacks();
}
