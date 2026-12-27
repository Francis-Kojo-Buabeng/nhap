import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/number_badge.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';
import 'package:nhap/features/sos/emergency_map_data.dart';
import 'package:nhap/features/sos/map_areas.dart';

/// Draws the bundled map with "You" and the hospital pins. Needs no internet.
///
/// Without [onSelect] it is a still picture that lets the page scroll.
class EmergencyMap extends StatelessWidget {
  const EmergencyMap({
    required this.data,
    required this.padding,
    this.controller,
    this.selectedId,
    this.onSelect,
    super.key,
  });

  final EmergencyMapData data;

  /// Space to keep clear of pins, for the buttons and text on top of the map.
  final EdgeInsets padding;
  final MapController? controller;
  final String? selectedId;
  final ValueChanged<String>? onSelect;

  static CameraFit fit(EmergencyMapData data, EdgeInsets padding) =>
      CameraFit.coordinates(
        coordinates: data.frame,
        padding: padding,
        maxZoom: 15,
        minZoom: 5,
      );

  @override
  Widget build(BuildContext context) {
    final nearest = data.nearest;
    // The two labels point away from each other, or they would cover the line
    // and "You" when the hospital is close.
    final youAreNorth = switch ((data.you, nearest)) {
      (final you?, final nearest?) =>
        you.latitude > pointOf(nearest.facility).latitude,
      _ => null,
    };
    final map = FlutterMap(
      mapController: controller,
      options: MapOptions(
        // Used for a moment before the fit. The default is outside the limit.
        initialCenter: ghanaArea.bounds.center,
        initialCameraFit: fit(data, padding),
        minZoom: 5,
        maxZoom: 16,
        backgroundColor: AppColors.mapLand,
        cameraConstraint: CameraConstraint.containCenter(
          bounds: ghanaArea.bounds,
        ),
        interactionOptions: InteractionOptions(
          // Turning the map would only make it harder to read.
          flags: onSelect == null
              ? InteractiveFlag.none
              : InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        _tiles(ghanaArea),
        for (final area in townAreas) _tiles(area),
        if ((data.you, nearest) case (final you?, final nearest?))
          PolylineLayer(
            polylines: [
              Polyline(
                points: [you, pointOf(nearest.facility)],
                strokeWidth: 4,
                color: AppColors.ink,
                pattern: StrokePattern.dashed(segments: [8, 8]),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            // Last is on top: "You", then the nearest unit, are never covered.
            for (final unit in data.units.reversed)
              _marker(
                pointOf(unit.facility),
                _Pin(
                  unit: unit,
                  isSelected: unit.facility.id == selectedId,
                  labelAbove: unit == nearest && youAreNorth == false,
                  onTap: onSelect == null
                      ? null
                      : () => onSelect!(unit.facility.id),
                ),
              ),
            if (data.you case final you?)
              _marker(
                you,
                _You(
                  isLastKnown: data.isLastKnown,
                  labelAbove: youAreNorth ?? false,
                ),
              ),
          ],
        ),
      ],
    );
    // The list repeats every name at full size, so labels may stop growing.
    return MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: map);
  }

  static Widget _tiles(MapArea area) => TileLayer(
    urlTemplate: tilePath,
    tileProvider: AssetTileProvider(),
    tileBounds: area.bounds,
    // Half a level early: the map picks the closest whole zoom level.
    minZoom: area == ghanaArea ? 0 : area.minZoom - 0.5,
    minNativeZoom: area.minZoom,
    maxNativeZoom: area.maxZoom,
    tileDisplay: const TileDisplay.instantaneous(),
    tileUpdateTransformer: _loadThenPrune,
  );

  /// Loads the new tiles, then removes the old ones, as two separate steps.
  ///
  /// In one step, flutter_map 8.4 removes tiles as soon as all are loaded, but
  /// still by the position before the move. When the tiles are already in
  /// memory that is at once, so it removes the new ones and leaves holes.
  static final _loadThenPrune =
      StreamTransformer<TileUpdateEvent, TileUpdateEvent>.fromHandlers(
        handleData: (event, sink) {
          if (event.wasTriggeredByTap()) return;
          sink
            ..add(event.loadOnly())
            ..add(event.pruneOnly());
        },
      );

  static Marker _marker(LatLng point, Widget child) =>
      Marker(point: point, width: 180, height: 120, child: child);
}

/// Puts [symbol] exactly on the point and [label] below or above it.
class _Labelled extends StatelessWidget {
  const _Labelled({
    required this.symbol,
    required this.label,
    required this.labelAbove,
    this.labelStart = 82,
  });

  final Widget symbol;
  final Widget? label;
  final bool labelAbove;

  /// Where the label starts, from the far side of the 120 high marker.
  final double labelStart;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Center(child: symbol),
      if (label case final label?)
        Positioned(
          top: labelAbove ? null : labelStart,
          bottom: labelAbove ? labelStart : null,
          left: 0,
          right: 0,
          child: Center(child: label),
        ),
    ],
  );
}

class _You extends StatelessWidget {
  const _You({required this.isLastKnown, required this.labelAbove});

  final bool isLastKnown;
  final bool labelAbove;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: _Labelled(
      symbol: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: AppColors.ink,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.card, width: 4),
        ),
      ),
      label: MapLabel(isLastKnown ? 'You were here' : 'You'),
      labelAbove: labelAbove,
      labelStart: 74, // The dot is smaller than a pin.
    ),
  );
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.unit,
    required this.isSelected,
    required this.labelAbove,
    required this.onTap,
  });

  final MapUnit unit;
  final bool isSelected;
  final bool labelAbove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isNearest = unit.number == 1;
    final distance = switch (unit.distanceKm) {
      final km? => ' ${formatDistance(km)}',
      null => '',
    };
    // Names would cover each other when the map is zoomed out.
    final showLabel =
        isNearest || isSelected || MapCamera.of(context).zoom >= 11;
    return _Labelled(
      symbol: Semantics(
        button: true,
        selected: isSelected,
        label: '${unit.facility.name}$distance',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: NumberBadge(
                unit.number,
                size: isNearest || isSelected ? 42 : 32,
              ),
            ),
          ),
        ),
      ),
      labelAbove: labelAbove,
      label: showLabel
          ? IgnorePointer(
              child: MapLabel('${pinName(unit.facility.name)}$distance'),
            )
          : null,
    );
  }
}

/// White text label on the map.
class MapLabel extends StatelessWidget {
  const MapLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: AppColors.card,
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    ),
  );
}

/// The app cannot work out roads offline, so the line must not look like one.
const straightLineNote = 'Straight line, not a route';

/// Both credits are required by the licences of the map data and its format.
const mapCredit = '© OpenStreetMap contributors, © OpenMapTiles';

/// [mapCredit] on a pale strip, so place names under it do not hide it.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.card.withValues(alpha: 0.85),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      // Grows less than other text, so it stays on one line on small phones
      // and leaves room for the map.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: Text(
          mapCredit,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontSize: 11, color: AppColors.ink),
        ),
      ),
    ),
  );
}
