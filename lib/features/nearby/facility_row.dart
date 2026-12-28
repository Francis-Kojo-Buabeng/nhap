import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/nearby/number_badge.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

/// One hospital with Navigate and Call, for the list and the map.
class FacilityRow extends ConsumerWidget {
  const FacilityRow({
    required this.facility,
    required this.number,
    required this.distanceKm,
    super.key,
  });

  final Facility facility;

  /// The same number as its pin on the map.
  final int? number;

  /// Null when it was not measured from the person. Shows the district instead.
  final double? distanceKm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (status, statusColor) = _status(facility.operationalStatus);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          NumberBadge(number),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  facility.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SecondaryText(
                  [
                    switch (distanceKm) {
                      final km? => formatDistance(km),
                      null => facility.district,
                    },
                    'emergency',
                    for (final extra in facility.capabilities)
                      extra.toLowerCase(),
                  ].join(', '),
                ),
                Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                LastUpdatedLabel(facility.updatedAt),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.near_me_outlined,
            label: 'Navigate to ${facility.name}',
            background: AppColors.primaryTint,
            foreground: AppColors.primary,
            onPressed: () => openDirections(
              context,
              ref,
              Coordinates(
                latitude: facility.latitude,
                longitude: facility.longitude,
              ),
            ),
          ),
          RoundIconButton(
            icon: Icons.phone_outlined,
            label: 'Call ${facility.name}',
            background: AppColors.primary,
            foreground: AppColors.card,
            onPressed: () => callNumber(context, ref, facility.emergencyPhone),
          ),
        ],
      ),
    );
  }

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
