import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';

// Both show the bundled copy at once, then the saved copy if it is newer, then
// ask the server one time per launch. A call button must never wait for a slow
// cache.

final emergencyNumbersProvider =
    AsyncNotifierProvider<EmergencyNumbersNotifier, EmergencyNumberList>(
      EmergencyNumbersNotifier.new,
    );

class EmergencyNumbersNotifier extends AsyncNotifier<EmergencyNumberList> {
  @override
  Future<EmergencyNumberList> build() async {
    onFirstSignIn(ref, () => unawaited(_update()));
    final bundled = await ref
        .watch(emergencyRepositoryProvider)
        .getBundledEmergencyNumbers();
    unawaited(Future(_update)); // After build, so it cannot be overwritten.
    return bundled;
  }

  Future<void> _update() async {
    if (!ref.mounted) return;
    final repository = ref.read(emergencyRepositoryProvider);
    final saved = await repository.getEmergencyNumbers();
    if (!ref.mounted) return;
    state = AsyncData(saved);
    final newest = await repository.refreshEmergencyNumbers();
    if (ref.mounted) state = AsyncData(newest);
  }
}

/// The ambulance number, or null in the moment before the data is read.
final ambulanceNumberProvider = Provider<String?>(
  (ref) => ref
      .watch(emergencyNumbersProvider)
      .value
      ?.numbers
      .where((n) => n.code == ambulanceCode)
      .firstOrNull
      ?.number,
);

const ambulanceCode = 'AMBULANCE';

final guidesProvider =
    AsyncNotifierProvider<GuidesNotifier, List<KnowledgePack>>(
      GuidesNotifier.new,
    );

class GuidesNotifier extends AsyncNotifier<List<KnowledgePack>> {
  @override
  Future<List<KnowledgePack>> build() async {
    onFirstSignIn(ref, () => unawaited(_update()));
    final bundled = await ref
        .watch(emergencyRepositoryProvider)
        .getBundledKnowledgePacks();
    unawaited(Future(_update)); // After build, so it cannot be overwritten.
    return bundled;
  }

  Future<void> _update() async {
    if (!ref.mounted) return;
    final repository = ref.read(emergencyRepositoryProvider);
    final saved = await repository.getKnowledgePacks();
    if (!ref.mounted) return;
    state = AsyncData(saved);
    final newest = await repository.refreshKnowledgePacks();
    if (ref.mounted) state = AsyncData(newest);
  }
}
