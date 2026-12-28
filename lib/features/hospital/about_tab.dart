import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/nearby/facility_photo.dart';

/// Facts about the hospital. All of them are bundled, so this tab works on a
/// first launch with no internet.
class AboutTab extends ConsumerWidget {
  const AboutTab(this.facility, {super.key});

  final Facility facility;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(reviewsProvider(facility.id)).value;
    // The hospital's own number stands in until the reviews are read.
    final rating = reviews == null
        ? (facility.reviewCount == 0 ? null : facility.averageRating)
        : averageRating(reviews);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: FacilityPhoto(
              facility.photoUrl,
              width: double.infinity,
              height: 140,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Text(facility.aboutFullText),
        ),
        InfoCard(title: 'Address', details: facility.address),
        InfoCard(
          title: 'Beds free',
          trailing: Text(
            '${facility.availableBeds}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        InfoCard(title: 'Capabilities', details: capabilitiesText(facility)),
        InfoCard(
          title: 'Emergency contact',
          details: 'Hospital emergency desk',
          trailing: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.sos),
            onPressed: () => callNumber(context, ref, facility.emergencyPhone),
            child: const Text('Call', semanticsLabel: 'Call emergency desk'),
          ),
        ),
        InfoCard(
          title: 'Patient reviews',
          details: 'Read about visits',
          onTap: () => unawaited(context.push(AppRoutes.reviews(facility.id))),
          trailing: rating == null
              ? const Icon(Icons.chevron_right, color: AppColors.primary)
              : Semantics(
                  label: '${rating.toStringAsFixed(1)} out of 5',
                  excludeSemantics: true,
                  child: Row(
                    spacing: 4,
                    children: [
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.star,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: LastUpdatedLabel(facility.updatedAt),
        ),
      ],
    );
  }
}

/// "24-hour emergency, ambulance, laboratory".
String capabilitiesText(Facility facility) {
  final all = [
    if (facility.has24hrEmergency) '24-hour emergency',
    if (facility.hasAmbulance) 'ambulance',
    for (final extra in facility.capabilities) extra.toLowerCase(),
  ];
  return all.isEmpty ? 'None listed' : all.join(', ');
}
