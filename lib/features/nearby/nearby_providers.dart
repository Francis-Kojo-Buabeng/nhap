import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/repositories/location_repository.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

/// All facilities. Shows the bundled copy at once, then the saved copy if it is
/// newer, then asks the server one time per launch.
final facilitiesProvider =
    AsyncNotifierProvider<FacilitiesNotifier, List<Facility>>(
      FacilitiesNotifier.new,
    );

class FacilitiesNotifier extends AsyncNotifier<List<Facility>> {
  @override
  Future<List<Facility>> build() async {
    onFirstSignIn(ref, () => unawaited(refresh()));
    final bundled = await ref
        .watch(facilityRepositoryProvider)
        .getBundledFacilities();
    unawaited(Future(_update)); // After build, so it cannot be overwritten.
    return bundled;
  }

  Future<void> _update() async {
    if (!ref.mounted) return;
    final saved = await ref.read(facilityRepositoryProvider).getFacilities();
    if (!ref.mounted) return;
    state = AsyncData(saved);
    await refresh();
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
    this.problem,
    this.district,
  });

  final DevicePosition? position;

  /// True when [position] is an older one the phone saved, not a fresh one.
  final bool isLastKnown;
  final bool isLocating;

  /// Why there is no fresh position. Null while locating, or when there is one.
  final LocationProblem? problem;

  /// The person's own choice. It wins over [position].
  final String? district;
}

final nearbyOriginProvider =
    NotifierProvider<NearbyOriginNotifier, NearbyOrigin>(
      NearbyOriginNotifier.new,
    );

class NearbyOriginNotifier extends Notifier<NearbyOrigin> {
  bool _openedSettings = false;

  @override
  NearbyOrigin build() {
    final lifecycle = AppLifecycleListener(onResume: _onResume);
    ref.onDispose(lifecycle.dispose);
    unawaited(Future(_locate));
    return const NearbyOrigin(isLocating: true);
  }

  void chooseDistrict(String district) => state = NearbyOrigin(
    position: state.position,
    isLastKnown: state.isLastKnown,
    isLocating: state.isLocating,
    problem: state.problem,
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

  /// Opens the settings page for the current problem. When the person comes
  /// back, the app looks for them again by itself.
  Future<void> openSettings() async {
    final problem = state.problem;
    if (problem == null) return;
    _openedSettings = true;
    await ref.read(locationRepositoryProvider).openSettings(problem);
  }

  /// Location may have been switched on while the app was in the background.
  ///
  /// Does nothing after a plain refusal: closing the permission question also
  /// counts as coming back, so retrying would ask the person twice.
  void _onResume() {
    if (_openedSettings || state.problem == LocationProblem.turnedOff) {
      _openedSettings = false;
      if (!state.isLocating) unawaited(_retry());
    }
  }

  Future<void> _retry() {
    state = NearbyOrigin(
      position: state.position,
      isLastKnown: state.isLastKnown,
      isLocating: true,
      district: state.district,
    );
    return _locate();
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
    if (current.position case final position?) {
      _setPosition(position, isLastKnown: false, isLocating: false);
      return;
    }
    // Ask again: permission may have been given only a moment ago.
    final fallback = lastKnown ?? await location.getLastKnownPosition();
    if (!ref.mounted) return;
    _setPosition(
      fallback ?? state.position,
      isLastKnown: true,
      isLocating: false,
      problem: current.problem,
    );
  }

  void _setPosition(
    DevicePosition? position, {
    required bool isLastKnown,
    required bool isLocating,
    LocationProblem? problem,
  }) => state = NearbyOrigin(
    position: position,
    isLastKnown: isLastKnown,
    isLocating: isLocating,
    problem: problem,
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

/// A facility for a list. The distance is null when it was not measured from the
/// person: there is no position, or they chose a district.
typedef ListedFacility = ({Facility facility, double? distanceKm});

/// Every facility, nearest first once there is a position or a district. Unlike
/// [nearestFacilitiesProvider], it never waits for one.
final listedFacilitiesProvider = Provider<AsyncValue<List<ListedFacility>>>((
  ref,
) {
  final hasDistrict = ref.watch(
    nearbyOriginProvider.select((origin) => origin.district != null),
  );
  if (ref.watch(nearestFacilitiesProvider).value case final ranked?) {
    return AsyncData([
      for (final (:facility, :distanceKm) in ranked)
        (facility: facility, distanceKm: hasDistrict ? null : distanceKm),
    ]);
  }
  return ref
      .watch(facilitiesProvider)
      .whenData(
        (facilities) => [
          for (final facility in facilities)
            (facility: facility, distanceKm: null),
        ],
      );
});

/// The part of [nearestFacilitiesProvider] that can treat an emergency.
final nearestEmergencyUnitsProvider =
    Provider<AsyncValue<List<RankedFacility>?>>(
      (ref) => ref
          .watch(nearestFacilitiesProvider)
          .whenData(
            (ranked) =>
                ranked?.where((r) => isEmergencyUnit(r.facility)).toList(),
          ),
    );

/// One hospital, or null while loading or when nobody has this ID.
final facilityProvider = Provider.autoDispose.family<Facility?, String>(
  (ref, facilityId) => ref
      .watch(facilitiesProvider)
      .value
      ?.where((facility) => facility.id == facilityId)
      .firstOrNull,
);
