import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/repositories/location_repository.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

/// Emergency units in order of distance. Asks for a district when the phone's
/// position is not known. Works with no internet. Does not scroll by itself.
class NearestFacilitiesView extends ConsumerWidget {
  const NearestFacilitiesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(nearbyOriginProvider);
    final nearest = ref.watch(nearestEmergencyUnitsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (nearest) {
        AsyncValue(hasError: true) => [
          const Text('We could not load the hospitals.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => ref.invalidate(facilitiesProvider),
            child: const Text('Try again'),
          ),
        ],
        AsyncValue(:final value?) => [
          _OriginHeader(origin: origin),
          const SizedBox(height: 12),
          if (value.isEmpty)
            const Text('No emergency units are saved on this phone.'),
          for (final item in value)
            _FacilityCard(item: item, showDistance: origin.district == null),
        ],
        // Loading the bundled copy takes a moment; finding a position can take
        // many seconds, so the district button is there from the start.
        _ => [_LocationNeeded(origin: origin)],
      },
    );
  }
}

class _OriginHeader extends ConsumerWidget {
  const _OriginHeader({required this.origin});

  final NearbyOrigin origin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final district = origin.district;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nearest emergency units',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(_description(context), style: _secondaryStyle(context)),
        // Something exact to read out to the ambulance service.
        if (origin.position case final position?
            when district == null && !origin.isLastKnown)
          Text(
            '${position.coordinates.latitude.toStringAsFixed(5)}, '
            '${position.coordinates.longitude.toStringAsFixed(5)}. '
            'Updated ${_time(context, position.recordedAt)}',
            style: _secondaryStyle(context),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _chooseDistrict(context, ref),
              child: Text(
                district == null ? 'Choose your district' : 'Change district',
              ),
            ),
            if (district != null)
              OutlinedButton(
                onPressed: () =>
                    ref.read(nearbyOriginProvider.notifier).usePhoneLocation(),
                child: const Text('Use my location'),
              )
            else if (origin.isLastKnown && !origin.isLocating)
              OutlinedButton(
                onPressed: () => _fixLocation(ref, origin.problem),
                child: Text(_fixLabel(origin.problem)),
              ),
          ],
        ),
      ],
    );
  }

  String _description(BuildContext context) {
    if (origin.district case final district?) return 'Around $district';
    final position = origin.position;
    if (position == null || !origin.isLastKnown) {
      return 'From where you are now';
    }
    return 'From your last known location, '
        '${_date(context, position.recordedAt)} at '
        '${_time(context, position.recordedAt)}';
  }
}

class _LocationNeeded extends ConsumerWidget {
  const _LocationNeeded({required this.origin});

  final NearbyOrigin origin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (title, message) = _explanation();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primaryTint,
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: _secondaryStyle(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!origin.isLocating) ...[
          FilledButton(
            onPressed: () => _fixLocation(ref, origin.problem),
            child: Text(_fixLabel(origin.problem)),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton(
          onPressed: () => _chooseDistrict(context, ref),
          child: const Text('Choose your district'),
        ),
      ],
    );
  }

  (String, String) _explanation() {
    if (origin.isLocating) {
      return (
        'Finding your location',
        'This can take a moment. You can also choose your district to see '
            'hospitals.',
      );
    }
    return switch (origin.problem) {
      LocationProblem.turnedOff => (
        'Location is turned off',
        'Turn on location on your phone, or choose your district to see '
            'hospitals.',
      ),
      LocationProblem.blocked => (
        'NHAP cannot use your location',
        'Allow location for NHAP in your phone settings, or choose your '
            'district to see hospitals.',
      ),
      _ => (
        'We cannot find your location',
        'You can still call for help. Try again, or choose your district to '
            'see hospitals.',
      ),
    };
  }
}

/// Trying again cannot help when a phone setting is in the way.
bool _needsSettings(LocationProblem? problem) =>
    problem == LocationProblem.turnedOff || problem == LocationProblem.blocked;

String _fixLabel(LocationProblem? problem) => switch (problem) {
  LocationProblem.turnedOff => 'Turn on location',
  LocationProblem.blocked => 'Open settings',
  _ => 'Try again',
};

void _fixLocation(WidgetRef ref, LocationProblem? problem) {
  final origin = ref.read(nearbyOriginProvider.notifier);
  unawaited(
    _needsSettings(problem) ? origin.openSettings() : origin.usePhoneLocation(),
  );
}

class _FacilityCard extends ConsumerWidget {
  const _FacilityCard({required this.item, required this.showDistance});

  final RankedFacility item;
  final bool showDistance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = item.facility;
    final (status, statusColor) = _status(facility.operationalStatus);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    facility.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    [
                      showDistance
                          ? formatDistance(item.distanceKm)
                          : facility.district,
                      'emergency',
                      for (final extra in facility.capabilities)
                        extra.toLowerCase(),
                    ].join(', '),
                    style: _secondaryStyle(context),
                  ),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Last updated ${_date(context, facility.updatedAt)}',
                    style: _secondaryStyle(context),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              style: _roundButton(AppColors.primaryTint, AppColors.primary),
              tooltip: 'Navigate to ${facility.name}',
              icon: const Icon(Icons.near_me_outlined),
              onPressed: () => openDirections(
                context,
                ref,
                Coordinates(
                  latitude: facility.latitude,
                  longitude: facility.longitude,
                ),
              ),
            ),
            IconButton.filled(
              style: _roundButton(AppColors.primary, AppColors.card),
              tooltip: 'Call ${facility.name}',
              icon: const Icon(Icons.phone_outlined),
              onPressed: () =>
                  callNumber(context, ref, facility.emergencyPhone),
            ),
          ],
        ),
      ),
    );
  }

  static ButtonStyle _roundButton(Color background, Color foreground) =>
      IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        fixedSize: const Size.square(48),
      );

  static (String, Color) _status(OperationalStatus status) => switch (status) {
    OperationalStatus.open => ('Open', AppColors.onDuty),
    OperationalStatus.limited => ('Limited service', AppColors.pending),
    OperationalStatus.equipmentDown => (
      'Some equipment not working',
      AppColors.pending,
    ),
    OperationalStatus.closed => ('Closed', AppColors.sos),
  };
}

/// "850 m", "1.2 km" or "218 km".
String formatDistance(double km) {
  final metres = (km * 100).round() * 10; // To the nearest 10 m.
  if (metres < 1000) return '$metres m';
  return '${km.toStringAsFixed(km < 9.95 ? 1 : 0)} km';
}

Future<void> _chooseDistrict(BuildContext context, WidgetRef ref) async {
  // Take the notifier first: this widget may be gone when the sheet closes.
  final origin = ref.read(nearbyOriginProvider.notifier);
  final district = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.card,
    builder: (context) => const _DistrictSheet(),
  );
  if (district != null) origin.chooseDistrict(district);
}

class _DistrictSheet extends ConsumerWidget {
  const _DistrictSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities =
        ref.watch(facilitiesProvider).value ?? const <Facility>[];
    final regions = {for (final f in facilities) f.district: f.region};
    final districts = regions.keys.toList()..sort();
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Choose your district',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
        for (final district in districts)
          ListTile(
            title: Text(district),
            subtitle: Text('${regions[district]} Region'),
            onTap: () => Navigator.pop(context, district),
          ),
      ],
    );
  }
}

TextStyle? _secondaryStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.secondary);

String _date(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatShortDate(date.toLocal());

String _time(BuildContext context, DateTime date) => MaterialLocalizations.of(
  context,
).formatTimeOfDay(TimeOfDay.fromDateTime(date.toLocal()));
