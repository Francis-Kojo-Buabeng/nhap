import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/features/nearby/facility_photo.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/hours_pill.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// The basic facts about one hospital, all of them bundled, so it works on a
/// first launch with no internet. Task 7 replaces it with the four-tab page.
class HospitalScreen extends ConsumerWidget {
  const HospitalScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listed = ref.watch(listedFacilitiesProvider);
    final items = listed.value;
    final item = items?.where((i) => i.facility.id == facilityId).firstOrNull;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(title: item?.facility.name ?? 'Hospital'),
          Expanded(
            child: switch (item) {
              final item? => _Hospital(item),
              null when listed.hasError => Center(
                child: FilledButton(
                  onPressed: () => ref.invalidate(facilitiesProvider),
                  child: const Text(
                    'We could not load the hospital. Try again',
                  ),
                ),
              ),
              null => Center(
                child: items == null
                    ? const CircularProgressIndicator()
                    : const Text('This hospital is not saved on this phone.'),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _Hospital extends ConsumerWidget {
  const _Hospital(this.item);

  final ListedFacility item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = item.facility;
    final now = ref.watch(ghanaTimeProvider);
    final (status, color) = statusOf(facility, now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: FacilityPhoto(
            facility.photoUrl,
            width: double.infinity,
            height: 180,
          ),
        ),
        const SizedBox(height: 12),
        StatusText(status, color: color),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: HoursPill(hoursOf(facility, now)),
        ),
        const SizedBox(height: 6),
        Text(placeAndNhis(item)),
        Text(facility.address),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => callNumber(context, ref, facility.deskPhone),
          icon: const Icon(Icons.phone_outlined),
          label: const Text('Call desk'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => openDirections(
            context,
            ref,
            Coordinates(
              latitude: facility.latitude,
              longitude: facility.longitude,
            ),
          ),
          icon: const Icon(Icons.near_me_outlined),
          label: const Text('Navigate'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () =>
              unawaited(context.push(AppRoutes.bookAt(facility.id))),
          icon: const Icon(Icons.calendar_today_outlined),
          label: const Text('Book a visit'),
        ),
        const SizedBox(height: 18),
        const SectionHeading('About'),
        const SizedBox(height: 4),
        Text(facility.aboutFullText),
        const SizedBox(height: 12),
        LastUpdatedLabel(facility.updatedAt),
      ],
    );
  }
}
