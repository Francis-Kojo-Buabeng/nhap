import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

/// All facilities. Shows the local copy at once, then asks the server for newer
/// data one time per launch.
final facilitiesProvider =
    AsyncNotifierProvider<FacilitiesNotifier, List<Facility>>(
      FacilitiesNotifier.new,
    );

class FacilitiesNotifier extends AsyncNotifier<List<Facility>> {
  @override
  Future<List<Facility>> build() async {
    final local = await ref.watch(facilityRepositoryProvider).getFacilities();
    unawaited(Future(refresh)); // After build, so it cannot be overwritten.
    return local;
  }

  /// Asks the server for newer data. Offline, it keeps what is shown.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    final newest = await ref
        .read(facilityRepositoryProvider)
        .refreshFacilities();
    if (ref.mounted) state = AsyncData(newest);
  }
}

/// Where to measure distances from.
class NearbyOrigin {
  const NearbyOrigin({
    this.position,
    this.isLastKnown = false,
    this.isLocating = false,
    this.district,
  });

  final DevicePosition? position;

  /// True when [position] is an older one the phone saved, not a fresh one.
  final bool isLastKnown;
  final bool isLocating;

  /// The person's own choice. It wins over [position].
  final String? district;
}

final nearbyOriginProvider =
    NotifierProvider<NearbyOriginNotifier, NearbyOrigin>(
      NearbyOriginNotifier.new,
    );

class NearbyOriginNotifier extends Notifier<NearbyOrigin> {
  @override
  NearbyOrigin build() {
    unawaited(Future(_locate));
    return const NearbyOrigin(isLocating: true);
  }

  void chooseDistrict(String district) => state = NearbyOrigin(
    position: state.position,
    isLastKnown: state.isLastKnown,
    isLocating: state.isLocating,
    district: district,
  );

  /// Goes back to the phone's position, and looks for a fresh one.
  Future<void> usePhoneLocation() async {
    final wasLocating = state.isLocating;
    state = NearbyOrigin(
      position: state.position,
      isLastKnown: state.isLastKnown,
      isLocating: true,
    );
    if (!wasLocating) await _locate();
  }

  /// Shows the last known position straight away, then replaces it with a fresh
  /// one. Without a fresh one, it keeps the last known.
  Future<void> _locate() async {
    if (!ref.mounted) return;
    final location = ref.read(locationRepositoryProvider);

    final lastKnown = await location.getLastKnownPosition();
    if (!ref.mounted) return;
    if (lastKnown != null) {
      _setPosition(lastKnown, isLastKnown: true, isLocating: true);
    }

    final current = await location.getCurrentPosition();
    if (!ref.mounted) return;
    if (current != null) {
      _setPosition(current, isLastKnown: false, isLocating: false);
      return;
    }
    // Ask again: permission may have been given only a moment ago.
    final fallback = lastKnown ?? await location.getLastKnownPosition();
    if (!ref.mounted) return;
    _setPosition(
      fallback ?? state.position,
      isLastKnown: true,
      isLocating: false,
    );
  }

  void _setPosition(
    DevicePosition? position, {
    required bool isLastKnown,
    required bool isLocating,
  }) => state = NearbyOrigin(
    position: position,
    isLastKnown: isLastKnown,
    isLocating: isLocating,
    district: state.district,
  );
}

/// Facilities, nearest first, or null until there is a position or a district.
final nearestFacilitiesProvider = FutureProvider<List<RankedFacility>?>((
  ref,
) async {
  final origin = ref.watch(nearbyOriginProvider);
  final facilities = await ref.watch(facilitiesProvider.future);
  final district = origin.district;
  final from = district == null
      ? origin.position?.coordinates
      : districtCentre(facilities, district);
  return from == null ? null : rankFacilities(facilities, from);
});
