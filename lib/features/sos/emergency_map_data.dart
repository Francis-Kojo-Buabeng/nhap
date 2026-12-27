import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';
import 'package:nhap/features/sos/map_areas.dart';

/// A pin. [number] is its place in the list on SOS. It is null when there is no
/// position or district to put the units in order. [distanceKm] is null unless
/// it was measured from the person.
typedef MapUnit = ({Facility facility, int? number, double? distanceKm});

/// What the emergency map shows.
class EmergencyMapData {
  const EmergencyMapData({
    required this.units,
    required this.frame,
    this.you,
    this.isLastKnown = false,
  });

  final List<MapUnit> units;

  /// The points that must be in view when the map opens.
  final List<LatLng> frame;

  final LatLng? you;
  final bool isLastKnown;

  /// The unit the dashed line goes to. Null when there is no line to draw.
  MapUnit? get nearest => you == null ? null : units.firstOrNull;
}

final emergencyMapProvider = Provider<EmergencyMapData>((ref) {
  final origin = ref.watch(nearbyOriginProvider);
  final ranked = ref.watch(nearestEmergencyUnitsProvider).value;
  final wholeCountry = [ghanaArea.bounds.southWest, ghanaArea.bounds.northEast];
  if (ranked == null) {
    final all = ref.watch(facilitiesProvider).value ?? const <Facility>[];
    return EmergencyMapData(
      units: [
        for (final facility in all.where(isEmergencyUnit))
          (facility: facility, number: null, distanceKm: null),
      ],
      frame: wholeCountry,
    );
  }

  final byDistrict = origin.district != null;
  final here = origin.position?.coordinates;
  var you = byDistrict || here == null
      ? null
      : LatLng(here.latitude, here.longitude);
  // The bundled map ends at the border.
  if (you != null && !ghanaArea.bounds.contains(you)) you = null;
  return EmergencyMapData(
    units: [
      for (final (index, item) in ranked.indexed)
        (
          facility: item.facility,
          number: index + 1,
          distanceKm: byDistrict ? null : item.distanceKm,
        ),
    ],
    you: you,
    isLastKnown: origin.isLastKnown,
    frame: ranked.isEmpty || (you == null && !byDistrict)
        ? wholeCountry
        : [
            ?you,
            for (final item in unitsInView(ranked)) pointOf(item.facility),
          ],
  );
});

LatLng pointOf(Facility facility) =>
    LatLng(facility.latitude, facility.longitude);

/// The nearest unit, and up to two more if they are close. A far one would
/// shrink the map until nothing is readable.
List<RankedFacility> unitsInView(List<RankedFacility> ranked) {
  if (ranked.isEmpty) return const [];
  final limit = max(5, ranked.first.distanceKm * 2);
  return [
    ranked.first,
    ...ranked.skip(1).take(2).where((r) => r.distanceKm <= limit),
  ];
}

const _commonWords = {
  'hospital',
  'community',
  'regional',
  'government',
  'district',
  'municipal',
  'teaching',
};

/// "Effia Nkwanta" for "Effia Nkwanta Regional Hospital", to fit under a pin.
String pinName(String name) {
  final words = name.split(' ');
  while (words.length > 1 && _commonWords.contains(words.last.toLowerCase())) {
    words.removeLast();
  }
  return words.join(' ');
}
