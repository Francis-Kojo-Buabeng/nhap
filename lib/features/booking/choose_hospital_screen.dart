import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// Shown when "Book" was pressed without a hospital.
class ChooseHospitalScreen extends ConsumerWidget {
  const ChooseHospitalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listed = ref.watch(listedFacilitiesProvider);
    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(
            title: 'Which hospital?',
            subtitle: 'Book a visit',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                for (final item in listed.value ?? const <ListedFacility>[])
                  InfoCard(
                    title: item.facility.name,
                    details: placeAndNhis(item),
                    onTap: () => unawaited(
                      context.push(AppRoutes.bookAt(item.facility.id)),
                    ),
                  ),
                if (listed.hasError)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: FilledButton(
                      onPressed: () => ref.invalidate(facilitiesProvider),
                      child: const Text(
                        'We could not load the hospitals. Try again',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
