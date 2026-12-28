import 'package:nhap/core/utils/haversine_calculator.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';

/// A facility and its straight-line distance from the person.
typedef RankedFacility = ({Facility facility, double distanceKm});

/// Sorts [facilities] by distance from [origin], nearest first.
List<RankedFacility> rankFacilities(
  Iterable<Facility> facilities,
  Coordinates origin,
) => [
  for (final facility in facilities)
    (
      facility: facility,
      distanceKm: haversineKm(origin, _coordinatesOf(facility)),
    ),
]..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

/// Whether SOS should send someone here: 24-hour emergency care, and not closed.
bool isEmergencyUnit(Facility facility) =>
    facility.has24hrEmergency &&
    facility.operationalStatus != OperationalStatus.closed;

/// The middle of the facilities in [district], or null if it has none.
///
/// The app has no map of district borders, so this stands in for the person's
/// position. It is good enough to put hospitals in order, but not to show a
/// distance.
Coordinates? districtCentre(Iterable<Facility> facilities, String district) {
  final inDistrict = facilities.where((f) => f.district == district).toList();
  if (inDistrict.isEmpty) return null;
  double average(double Function(Facility facility) valueOf) =>
      inDistrict.map(valueOf).reduce((a, b) => a + b) / inDistrict.length;
  return Coordinates(
    latitude: average((f) => f.latitude),
    longitude: average((f) => f.longitude),
  );
}

Coordinates _coordinatesOf(Facility facility) =>
    Coordinates(latitude: facility.latitude, longitude: facility.longitude);

/// "850 m", "1.2 km" or "218 km".
String formatDistance(double km) {
  final metres = (km * 100).round() * 10; // To the nearest 10 m.
  if (metres < 1000) return '$metres m';
  return '${km.toStringAsFixed(km < 9.95 ? 1 : 0)} km';
}
