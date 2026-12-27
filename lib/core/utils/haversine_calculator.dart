import 'dart:math';

import 'package:nhap/domain/models/coordinates.dart';

/// The Earth's mean radius in kilometres.
const double _earthRadiusKm = 6371.0088;

/// The straight-line distance between two points on the Earth, in kilometres.
///
/// This is the Haversine formula. It treats the Earth as a perfect ball, so it
/// can be wrong by about 0.5%. Roads are always longer than this distance.
double haversineKm(Coordinates from, Coordinates to) {
  final fromLat = _radians(from.latitude);
  final toLat = _radians(to.latitude);
  final halfLat = (toLat - fromLat) / 2;
  final halfLng = _radians(to.longitude - from.longitude) / 2;

  final a =
      pow(sin(halfLat), 2) + cos(fromLat) * cos(toLat) * pow(sin(halfLng), 2);
  // Rounding can push `a` just above 1 for opposite points, and asin would
  // then return NaN.
  return 2 * _earthRadiusKm * asin(sqrt(min(1, a)));
}

double _radians(double degrees) => degrees * pi / 180;
