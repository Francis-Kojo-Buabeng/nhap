import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/nearby/facility_photo.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/hours_pill.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// One hospital in the sideways row on Home, with Call and Book.
class FacilityCard extends ConsumerWidget {
  const FacilityCard(this.item, {super.key});

  final ListedFacility item;

  static const double _width = 262;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = item.facility;
    final now = ref.watch(ghanaTimeProvider);
    final (status, color) = statusOf(facility, now);
    final buttonStyle = FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return SizedBox(
      width: _width,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: InkWell(
                onTap: () =>
                    unawaited(context.push(AppRoutes.hospital(facility.id))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FacilityPhoto(
                      facility.photoUrl,
                      width: _width,
                      height: 124,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            facility.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SecondaryText(placeAndNhis(item)),
                          // "Open 24 hours" alone would hide this.
                          if (facility.operationalStatus ==
                              OperationalStatus.equipmentDown)
                            StatusText(status, color: color),
                          HoursPill(hoursOf(facility, now)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: FilledButton(
                      style: buttonStyle.copyWith(
                        backgroundColor: const WidgetStatePropertyAll(
                          AppColors.primaryTint,
                        ),
                        foregroundColor: const WidgetStatePropertyAll(
                          AppColors.primaryText,
                        ),
                      ),
                      onPressed: () =>
                          callNumber(context, ref, facility.deskPhone),
                      child: Text(
                        'Call',
                        semanticsLabel: 'Call ${facility.name}',
                      ),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      style: buttonStyle,
                      onPressed: () => unawaited(
                        context.push(AppRoutes.bookAt(facility.id)),
                      ),
                      child: Text(
                        'Book',
                        semanticsLabel: 'Book at ${facility.name}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
