import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

const _maxDoctors = 5;
const _maxHospitals = 3;

/// Doctors at the nearest hospitals. Empty when there is no position or no
/// doctor is saved, and Home then hides the row.
final nearbyDoctorsProvider = FutureProvider.autoDispose<List<Clinician>>((
  ref,
) async {
  // Watch only the IDs: the list is read again several times at launch, and
  // that must not repeat these reads.
  final ids = ref.watch(
    nearestFacilitiesProvider.select(
      (nearest) => nearest.value
          ?.take(_maxHospitals)
          .map((ranked) => ranked.facility.id)
          .join('/'),
    ),
  );
  // Look again after sign-in, and when the internet comes back.
  ref.watch(currentUidProvider);
  ref.watch(isConnectedProvider.select((connected) => connected.value));
  if (ids == null || ids.isEmpty) return const [];
  final roster = ref.watch(rosterRepositoryProvider);
  final doctors = <Clinician>[];
  try {
    for (final id in ids.split('/')) {
      doctors.addAll(await roster.getClinicians(id));
      if (doctors.length >= _maxDoctors) break;
    }
  } on DataUnavailableException {
    return const [];
  }
  return doctors.take(_maxDoctors).toList();
});

/// Doctors that match a search. Fails when none are saved and there is no
/// internet, which is different from finding none.
final doctorSearchProvider = FutureProvider.autoDispose
    .family<List<Clinician>, String>(
      (ref, query) =>
          ref.watch(rosterRepositoryProvider).searchClinicians(query),
    );
