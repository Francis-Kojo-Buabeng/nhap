import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A part of the map that ships inside the app, and its zoom levels.
///
/// Keep in step with `tools/tiles/render.js`, which draws the tiles.
class MapArea {
  MapArea(LatLng southWest, LatLng northEast, this.minZoom, this.maxZoom)
    : bounds = LatLngBounds(southWest, northEast);

  final LatLngBounds bounds;
  final int minZoom;
  final int maxZoom;
}

/// Drawn everywhere, so no one in Ghana sees an empty map.
final ghanaArea = MapArea(
  const LatLng(4.7, -3.3),
  const LatLng(11.2, 1.25),
  5,
  9,
);

/// Street detail, drawn on top of [ghanaArea].
final townAreas = [
  MapArea(
    const LatLng(6.58, -1.7),
    const LatLng(6.78, -1.45),
    10,
    14,
  ), // Kumasi
  MapArea(
    const LatLng(5.36, -2.22),
    const LatLng(5.52, -2.06),
    10,
    14,
  ), // Prestea
  MapArea(
    const LatLng(4.85, -1.84),
    const LatLng(5.01, -1.66),
    10,
    14,
  ), // Takoradi
];

/// One flat folder: Flutter needs every asset folder listed in pubspec.yaml.
const tilePath = 'assets/tiles/{z}_{x}_{y}.webp';
