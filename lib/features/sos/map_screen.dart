import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/features/nearby/facility_row.dart';
import 'package:nhap/features/sos/emergency_map.dart';
import 'package:nhap/features/sos/emergency_map_data.dart';

/// The full map: drag, zoom, and tap a pin to call or navigate.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  /// Room for a pin and its label above the button and the notes.
  static const _padding = EdgeInsets.fromLTRB(78, 54, 78, 150);

  final _map = MapController();
  String? _selectedId;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _showStart() => _map.fitCamera(
    EmergencyMap.fit(ref.read(emergencyMapProvider), _padding),
  );

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(emergencyMapProvider);
    // Move to the person when they are found, but never again after that: they
    // may be looking at another part of the map.
    ref.listen(emergencyMapProvider, (before, now) {
      if (before?.you == null && now.you != null) _showStart();
    });

    final selected =
        data.units.where((u) => u.facility.id == _selectedId).firstOrNull ??
        data.units.where((u) => u.number == 1).firstOrNull;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Map'),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  EmergencyMap(
                    data: data,
                    padding: _padding,
                    controller: _map,
                    selectedId: selected?.facility.id,
                    onSelect: (id) => setState(() => _selectedId = id),
                  ),
                  if (data.you != null)
                    Positioned(
                      bottom: 52, // Above the credit, beside the note.
                      right: 12,
                      child: RoundIconButton(
                        icon: Icons.my_location,
                        label: 'Back to me',
                        background: AppColors.card,
                        foreground: AppColors.primary,
                        onPressed: _showStart,
                      ),
                    ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 0,
                    child: _Notes(hasLine: data.nearest != null),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: double.infinity,
                maxHeight: MediaQuery.sizeOf(context).height * 0.4,
              ),
              child: ColoredBox(
                color: AppColors.card,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: selected == null
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Tap a hospital to call or navigate.'),
                        )
                      : FacilityRow(
                          facility: selected.facility,
                          number: selected.number,
                          distanceKm: selected.distanceKm,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notes extends ConsumerWidget {
  const _Notes({required this.hasLine});

  final bool hasLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasLine) const IgnorePointer(child: MapLabel(straightLineNote)),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              onPressed: () => openWebPage(
                context,
                ref,
                'https://www.openstreetmap.org/copyright',
              ),
              child: const MapCredit(),
            ),
          ],
        ),
      );
}
