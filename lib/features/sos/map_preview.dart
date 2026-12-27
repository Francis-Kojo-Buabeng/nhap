import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';
import 'package:nhap/features/sos/emergency_map.dart';
import 'package:nhap/features/sos/emergency_map_data.dart';

/// The still map on SOS. Dragging it scrolls the page; tapping it opens the
/// full map.
class MapPreview extends ConsumerWidget {
  const MapPreview({super.key});

  static const height = 320.0;

  /// How far the white panel below covers the map.
  static const covered = 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(emergencyMapProvider);
    void open() => context.push(AppRoutes.emergencyMap);
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: _describe(data),
          image: true,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: open,
            child: AbsorbPointer(
              child: EmergencyMap(
                // A still map does not move by itself, so draw it again when
                // the points to show change.
                key: ValueKey(data.frame.join()),
                data: data,
                // Room for a pin and its label between the button and the
                // notes.
                padding: const EdgeInsets.fromLTRB(78, 108, 78, 126),
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 12,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: AppColors.card,
              foregroundColor: AppColors.primary,
            ),
            onPressed: open,
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open map'),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: covered + 4,
          child: IgnorePointer(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  if (data.nearest != null) const MapLabel(straightLineNote),
                  const MapCredit(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _describe(EmergencyMapData data) {
    final nearest = data.nearest;
    if (nearest == null) return 'Map of emergency units';
    return 'Map showing you and ${nearest.facility.name}, '
        '${formatDistance(nearest.distanceKm!)} away';
  }
}
